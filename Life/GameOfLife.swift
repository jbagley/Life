//
//  GameOfLife.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Accelerate
import Cocoa


let kWidth = 10
let kHeight = 10


public class GameOfLife : NSObject, NSCoding
{
   public override convenience init()
   {
      self.init(born: [3.0], staysAlive: [3.0, 6.0])
   }
   
   
   public init(born: [Float], staysAlive: [Float], initialDensity: Float = 0.2,
               rows: Int = kHeight, columns: Int = kWidth)
   {
      fBornRule = born
      fStaysAliveRule = staysAlive
      
      fCurrent = 0
      fWorlds = [World]()
      fSums = [Float]()
      
      super.init()
      
      self.resize(rows: rows, columns: columns)
      
      self.currentWorld.Seed(initialDensity)
   }
   
   
   public func tick()
   {
      let current = self.currentWorld
      
      let nextIndex = (fCurrent + 1) % fWorlds.count
      let next = fWorlds[nextIndex]
      
#if true
   
      // Slow, non-vectorized version
      current.ProcessCells { next[$0, $1] = self.ApplyRules(current[$0, $1], neighborhood: $2) }
      
#else
   
      // Calculate sums of neighbors by convolution.
   // THIS DOES NOT WRAP IGNORING FIRST AND LAST ROWS AND COLUMNS
      vDSP_vclr(&fSums, 1, vDSP_Length(fSums.count))
      vDSP_f3x3(&current.fGrid, vDSP_Length(current.fRows), vDSP_Length(current.fCols), &fSumKernel, &fSums)
      
      self.ApplyRulesToWorld(current, out: next)
   
#endif
      
      fCurrent = nextIndex
   }
   
   
   public func resize(rows rows: Int, columns: Int)
   {
      fWorlds = [ World(rows: rows, cols: columns), World(rows: rows, cols: columns) ]
      fSums = [Float](count: rows * columns, repeatedValue: 0.0)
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
      var i = 0
      for r in 0..<input.fRows
      {
         for c in 0..<input.fCols
         {
            let sum = fSums[i]; i += 1            // ++ going away in Swift 3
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
      }
   }
   
   private func ApplyRules(current: Float, neighborhood: Matrix) -> Float
   {
      var newVal: Float = 0.0 // die
      
      var sum: Float = 0.0
      neighborhood.forEach { sum += $0 }
      sum -= current // current is included in neighbor's array
      
      if (fBornRule.contains(sum))
      {
         newVal = 1.0 // live
      }
      else if (fStaysAliveRule.contains(sum))
      {
         newVal = current
      }
      
      return newVal
   }
   
   
   // MARK: NSCoding protocol
   //  for use with NSView's mandatory encoding
   
   required public init?(coder decoder: NSCoder)
   {
      fWorlds = [World]()
      fWorlds.reserveCapacity(2)
      
      fCurrent = 0
      fWorlds[fCurrent] = decoder.decodeObjectForKey("World") as! World
      
      fBornRule = decoder.decodeObjectForKey("BornRule") as! Array
      fStaysAliveRule = decoder.decodeObjectForKey("StaysAliveRule") as! Array
      
      fSums = [Float](count: fWorlds[0].length, repeatedValue: 0.0)
      
      super.init()
   }
   
   
   public func encodeWithCoder(aCoder: NSCoder)
   {
      aCoder.encodeObject(self.currentWorld, forKey: "World")
      aCoder.encodeObject(fBornRule, forKey: "BornRule")
      aCoder.encodeObject(fStaysAliveRule, forKey: "StaysAliveRule")
   }

   // MARK: Member vars
   
   var fCurrent = 0
   var fWorlds: [World]
   var currentWorld: World { return fWorlds[fCurrent] }
   
   var width: Int { return self.currentWorld.fCols }
   var height: Int { return self.currentWorld.fRows }
   
   var fBornRule: [Float]
   var fStaysAliveRule: [Float]
   
   var fSumKernel: [Float] = [1.0, 1.0, 1.0, 1.0, 0.0, 1.0, 1.0, 1.0, 1.0]
   var fSums: [Float]
}
