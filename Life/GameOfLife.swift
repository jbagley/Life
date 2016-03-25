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


public final class GameOfLife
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

      #if true
         
         // Slower, non-vectorized version
         current.ProcessCells
         {
            let currentState = current[$0, $1]
            var sum = -currentState  // current is included in neighbor's array
            for v in $2.fGrid
            {
               sum += v
            }
            next[$0, $1] = self.ApplyRules(currentState, neighborCount: sum)
         }
         
      #else
         
         // Calculate sums of neighbors by convolution using SIMD. (Even with copying this was about 4.6x faster on 300x300 grid)
         
         // We first must pad the grid to create desired wrapping at grid boundaries.
         // $$$ Is this faster? Can we easily keep the world always padded?
         vDSP_vclr(&fConvBuffer, 1, vDSP_Length(fConvBuffer.count))
         
         let rowLength = current.fCols
         let paddedRowLength = rowLength + 2
         
         var src = UnsafePointer<Float>(current.fGrid)
         var dest = UnsafeMutablePointer<Float>(fConvBuffer) + 1 // start dest aligned with where src will be copied to
         
         // cblas_scopy is supposedly even faster than memcpy
         // Copy last row to first in padded
         cblas_scopy(Int32(rowLength), src + rowLength * (current.fRows - 1), 1, dest, 1)
         
         // Copy first row to last in padded
         cblas_scopy(Int32(rowLength), src, 1, dest + paddedRowLength * current.fRows, 1)
         
         // Skip padding row to align with first grid row
         dest += paddedRowLength
         
         for _ in 0..<current.fRows
         {
            // Wrap values to padding columns.
            // $$$ Does this blow cache coherency?
            (dest - 1).memory = (src + rowLength - 1).memory
            (dest + rowLength).memory = src.memory
            
            cblas_scopy(Int32(rowLength), src, 1, dest, 1)
            
            src += rowLength
            dest += paddedRowLength
         }
         
         vDSP_vclr(&fSums, 1, vDSP_Length(fSums.count))
         vDSP_f3x3(&fConvBuffer, vDSP_Length(current.fRows + 2), vDSP_Length(paddedRowLength),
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
      var i = 1
      for r in 0..<input.fRows
      {
         for c in 0..<input.fCols
         {
            let sum: Float = fSums[i]; i += 1            // ++ operator going away in Swift 3
            if (fBornRule.contains(sum))
            {
               out[r, c] = 1.0
            }
            else if (fStaysAliveRule.contains(sum))
            {
               out[r, c] = input[r, c]
            }
            else
            {
               out[r, c] = 0.0
            }
         }
         i += 2 // skip padding
      }
   }
   
   private func ApplyRules(current: Float, neighborCount: Float) -> Float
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
   
   var fSumKernel: [Float] = [1.0, 1.0, 1.0, 1.0, 0.0, 1.0, 1.0, 1.0, 1.0]
   var fSums: [Float]
   var fConvBuffer: [Float]
   
   var width: Int { return self.currentWorld.fCols }
   var height: Int { return self.currentWorld.fRows }
}
