//
//  GameOfLife.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Accelerate
import Cocoa


let kDefaultWidth = 10
let kDefaultHeight = 10


/*final*/ public class GameOfLife
{
   public convenience init()
   {
      // Initialize with Conway's standard rules B2/S23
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
      
      self.currentWorld.Seed(initialDensity)
   }
   
   
   public func tick()
   {
      let current = self.currentWorld
      
      let nextIndex = (fCurrent + 1) % fWorlds.count
      let next = fWorlds[nextIndex]

      #if false
         
         // Slower, non-vectorized version
         current.ProcessCells { next[$0, $1] = self.NextState(current[$0, $1], neighborCount: $2) }
         
      #else
         
         // Calculate sums of neighbors by convolution using SIMD.
         // (Even with copying this was almost 5x faster)
         
         // We first must pad the grid to create desired wrapping at grid boundaries.
         // $$$ Can we easily keep the world always padded?
         
         let rowLength = current.fCols
         let paddedRowLength = rowLength + 2 // row length of fConvBuffer
         
         var src = UnsafePointer<Float>(current.fGrid)
         var dest = UnsafeMutablePointer<Float>(fConvBuffer) + paddedRowLength + 1
         for _ in 0..<current.fRows
         {
            cblas_scopy(Int32(rowLength), src, 1, dest, 1)
            src += rowLength
            dest += paddedRowLength
         }
         
         // Wrap values into padding of input which gives wrapping behavior when
         // convolving.
         let padRows = Int32(current.fRows + 2)
         
         // Wrap first and last rows
         cblas_scopy(Int32(paddedRowLength), &fConvBuffer + (padRows - 2) * paddedRowLength, 1,
                     &fConvBuffer, 1)
         cblas_scopy(Int32(paddedRowLength), &fConvBuffer + paddedRowLength, 1,
                     &fConvBuffer + (padRows - 1) * paddedRowLength, 1)
         
         // Wrap first and last columns, jumping ahead by one row at a time.
         cblas_scopy(padRows, &fConvBuffer + paddedRowLength - 2, Int32(paddedRowLength),
                     &fConvBuffer, Int32(paddedRowLength))
         cblas_scopy(padRows, &fConvBuffer + 1, Int32(paddedRowLength),
                     &fConvBuffer + paddedRowLength - 1, Int32(paddedRowLength))
         
         // Count neighbors.
         vDSP_f3x3(&fConvBuffer, vDSP_Length(padRows), vDSP_Length(paddedRowLength),
                   &fSumKernel, &fSums)
         
         // Copy back to world grid
         src = UnsafePointer<Float>(fConvBuffer) + paddedRowLength + 1
         dest = UnsafeMutablePointer<Float>(current.fGrid)
         for _ in 0..<current.fRows
         {
            cblas_scopy(Int32(rowLength), src, 1, dest, 1)
            src += paddedRowLength
            dest += rowLength
         }

         self.ApplyRulesToWorld(current, out: next)
         
      #endif

      fCurrent = nextIndex
   }
   
   
   public func resize(rows rows: Int, columns: Int)
   {
      fWorlds = [ World(rows: rows, cols: columns), World(rows: rows, cols: columns) ]
      
      let paddedSize = (rows + 2) * (columns + 2)
      fSums = [Float](count: paddedSize, repeatedValue: 0.0)
      fConvBuffer = [Float](count: paddedSize, repeatedValue: 0.0)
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
            out[r, c] = self.NextState(input[r, c], neighborCount: fSums[pi])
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
   

   // MARK: Member vars
   
   var fCurrent = 0
   var fWorlds: [World]
   var currentWorld: World { return fWorlds[fCurrent] }

   var fBornRule: [Float]
   var fStaysAliveRule: [Float]
   
   var fSumKernel: [Float] = [1, 1, 1,
                              1, 0, 1,
                              1, 1, 1]
   var fSums: [Float]
   var fConvBuffer: [Float]
   
   var width: Int { return self.currentWorld.fCols }
   var height: Int { return self.currentWorld.fRows }
}
