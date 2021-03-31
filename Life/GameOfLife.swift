//
//  GameOfLife.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Accelerate
import Cocoa


public let kDefaultWidth = 128
public let kDefaultHeight = 128


final public class GameOfLife
{
   public convenience init()
   {
      // Initialize with Conway's standard rules B3/S23
      self.init(born: [3.0], staysAlive: [2.0, 3.0])
   }
   
   
   public init(born: [Float], staysAlive: [Float], initialDensity: Float = 0.2,
               rows: Int = kDefaultHeight, columns: Int = kDefaultWidth)
   {
      fBornRule = born
      fStaysAliveRule = staysAlive
      
      fCurrent = 0
      fWorlds = [World]()
      fSums = [Float]()
      fConvBuffer = [Float]()

      self.resize(rows: rows, columns: columns)

      self.currentWorld.Seed(density: initialDensity)
   }
   
   public init(born: [Float], staysAlive: [Float],
               rows: Int = kDefaultHeight, columns: Int = kDefaultWidth)
   {
      fBornRule = born
      fStaysAliveRule = staysAlive
      
      fCurrent = 0
      fWorlds = [World]()
      fSums = [Float]()
      fConvBuffer = [Float]()
      
      self.resize(rows: rows, columns: columns)

      self.currentWorld.SeedX()
   }
   
   
   public func tick() -> Int
   {
      let current = self.currentWorld
      
      let nextIndex = (fCurrent + 1) % fWorlds.count
      let next = fWorlds[nextIndex]

      #if float

      // Slower, non-vectorized version
      current.ProcessCells { next[$0, $1] = self.NextState(current:[$0, $1], neighborCount: $2) }

      #else

      // Calculate sums of neighbors by convolution using SIMD.
      // (Even with copying this was almost 5x faster)

      // We first must pad the grid to create desired wrapping at grid boundaries.
      // $$$ Can we easily keep the world always padded?

      let rowLength = current.fCols
      let paddedRowLength = rowLength + 2 // row length of fConvBuffer

      current.fGrid.withUnsafeMutableBufferPointer { srcBuffer in

         var src = srcBuffer.baseAddress!

         fConvBuffer.withUnsafeMutableBufferPointer { convBuffer in

            let conv = convBuffer.baseAddress!

            var offset = paddedRowLength + 1;

            for _ in 0..<current.fRows
            {
               cblas_scopy(Int32(rowLength), src, 1, conv + offset, 1)
               src += rowLength
               offset += paddedRowLength
            }

            // Wrap values into padding of input which gives wrapping behavior when
            // convolving.
            let padRows = current.fRows + 2

            // Wrap first and last rows
            cblas_scopy(Int32(paddedRowLength), conv + (padRows - 2) * paddedRowLength, 1,
                        conv, 1)
            cblas_scopy(Int32(paddedRowLength), conv + paddedRowLength, 1,
                        conv + (padRows - 1) * paddedRowLength, 1)


            // Wrap first and last columns, jumping ahead by one row at a time.
            cblas_scopy(Int32(padRows), conv + paddedRowLength - 2, Int32(paddedRowLength),
                        conv, Int32(paddedRowLength))
            cblas_scopy(Int32(padRows), conv + 1, Int32(paddedRowLength),
                        conv + paddedRowLength - 1, Int32(paddedRowLength))

            // Count neighbors.
            vDSP_f3x3(conv, vDSP_Length(padRows), vDSP_Length(paddedRowLength),
                      &fSumKernel, &fSums)
         }
      }


      // Copy back to world grid
      current.fGrid.withUnsafeMutableBufferPointer { destBuffer in

         let dest = destBuffer.baseAddress!

         fConvBuffer.withUnsafeMutableBufferPointer { srcBuffer in

            var src = srcBuffer.baseAddress! + paddedRowLength + 1
            for r in 0..<current.fRows
            {
               cblas_scopy(Int32(rowLength), src, 1, dest + r * rowLength, 1)
               src += paddedRowLength
            }
         }
      }

      self.ApplyRulesToWorld(input: current, out: next)
         
      #endif

      fCurrent = nextIndex
      return self.population
   }
   
   
   public func resize(rows: Int, columns: Int)
   {
      fWorlds = [ World(rows: rows, cols: columns), World(rows: rows, cols: columns) ]
      
      let paddedSize = (rows + 2) * (columns + 2)
      fSums = [Float](repeating: 0.0, count: paddedSize)
      fConvBuffer = [Float](repeating: 0.0, count: paddedSize)
   }
   
   
   public func clear()
   {
      vDSP_vclr(&self.currentWorld.fGrid, 1, vDSP_Length(self.currentWorld.length))
   }
   
   
   /**
    * @returns true if the two worlds are equal. Only valid after Tick has been
    *               called at least once. Does not detect n-state repeating patterns.
    */
   public func reachedStasis() -> Bool
   {
      for i in 0..<(fWorlds.count - 1)
      {
         if (fWorlds[i].fGrid != fWorlds[i + 1].fGrid)
         {
            return false;
         }
      }
      return true
   }
   
   
   private func ApplyRulesToWorld(input: World, out: World)
   {
      let padCols = input.fCols + 2
      
      for r in 0..<input.fRows
      {
         for c in 0..<input.fCols
         {
            // fSums is size of padded matrix used for convolution. Skip first 
            // row and first cell in second row.
            let pi = (r + 1) * padCols + c + 1
            out[r, c] = self.NextState(current: input[r, c], neighborCount: fSums[pi])
         }
      }
   }
   
   private func NextState(current: Float, neighborCount: Float) -> Float
   {
      var newVal: Float = 0.0
      
      if (fBornRule.contains(neighborCount))
      {
         newVal = 1.0 // live
      }
      else if (fStaysAliveRule.contains(neighborCount))
      {
         newVal = current
      }
      
      return newVal
   }
   
   public func RuleString() -> String
   {
      var rule = "b"
      for b in fBornRule
      {
         rule += "\(Int(b))"
      }
      rule += "/s"
      for s in fStaysAliveRule
      {
         rule += "\(Int(s))"
      }
      return rule;
   }

   // MARK: Member vars
   
   var fCurrent = 0
   var fWorlds: [World]
   var currentWorld: World { return fWorlds[fCurrent] }
   var population: Int { return fWorlds[fCurrent].population }

   var fBornRule: [Float]
   var fStaysAliveRule: [Float]
   
   var fSumKernel: [Float] = [1, 1, 1,
                              1, 0, 1,
                              1, 1, 1]
   var fSums: [Float]
   var fConvBuffer: [Float]
   
   var width: Int { return self.currentWorld.fCols }
   var height: Int { return self.currentWorld.fRows }
   var count: Int { return self.currentWorld.fGrid.count }
}
