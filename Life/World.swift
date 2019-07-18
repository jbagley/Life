//
//  World.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Foundation


/*final*/ public class World : Matrix
{
   override init(rows: Int, cols: Int)
   {
      //assert(rows > 2, "World must have more than two rows.")
      //assert(cols > 2, "World must have more than two columns.")
      
      super.init(rows: rows, cols: cols)
   }
   
   
   func SeedX()
   {
      let midx = fCols / 2
      let midy = fRows / 2
      var dim = min(midx, midy) - 1
      for _ in 0..<midx
      {
         fGrid[(midy - dim) * fCols + midx - dim] = 1
         fGrid[(midy + dim) * fCols + midx - dim] = 1
         fGrid[(midy - dim) * fCols + midx + dim] = 1
         fGrid[(midy + dim) * fCols + midx + dim] = 1
         dim -= 1
      }
   }
   
   func RandomLiveOrDie(density: Float) -> Float
   {
      let randVal: Float = Float(arc4random()) / Float(RAND_MAX)
      return (randVal < density) ? 1 : 0
   }
   
   
   func Seed(density: Float)
   {
      fDensity = density;
      fGrid = fGrid.map { _ in return self.RandomLiveOrDie(density: density) }
   }
   

   func Seed()
   {
      //self.Seed(density: fDensity)
      self.SeedX()
   }
   
   
   func Row(_ r: Int) -> ArraySlice<Float>
   {
      assert(r >= 0 && r < fRows, "Invalid row requested: \(r).")
      let start = r * fCols
      return fGrid[start..<(start + fCols)]
   }
   
#if true // Preferring a vDSP solution to calculating sum of neighbors
   
   /**
    * Mapping function that provides neighbors of current cell in row-wise order from [-1,-1] to [+1, +1]
    * with wrapping to a closure which will return the new value of the cell.
    * Neighborhood includes current cell's value at its center.
    */
   func ProcessCells(closure: (_ row: Int, _ col: Int, _ neighborhood: Float) -> Void)
   {
      fRowSlices[0] = self.Row(fRows - 1)
      fRowSlices[1] = self.Row(0)
      fRowSlices[2] = self.Row(1)
      
      var nextRowIndex = 1

      var n = 0 // Current cell's direct index into fGrid
      for r in 0..<fRows
      {
         var prevCol = fCols - 1
         for c in 0..<fCols
         {
            let nextCol = (c + 1) % fCols

            let count = self.CountNeighbors(prevCol, next: nextCol,
                                 rowSlices: fRowSlices, rowLen: fCols) - fGrid[n]
            n += 1
            
            prevCol = c // update this here, so we call closure last for tail call elimination?
            
            closure(r, c, count)
         }
         
         nextRowIndex = (nextRowIndex + 1) % fRows
         fRowSlices.remove(at: 0)
         fRowSlices.append(self.Row(nextRowIndex))
      }
   }
   
   
   /**
    * @param prev The first column index to include; may be greater than next in
    *             which case the index will wrap back to the start of the line.
    * @param next The final column index to include which may be less than prev
    * @returns Array of the values of the three rows from prev to next, wrapping.
    */
   private func CountNeighbors(_ prev: Int, next: Int, rowSlices: [ArraySlice<Float>],
                                    rowLen: Int) -> Float
   {
      assert(prev != next, "Invalid column range passed to gather neighbors, column \(prev) to \(next).")

      let end = (next + 1) % rowLen
      
      var count: Float = 0.0
      for row in rowSlices
      {
         // ArraySlices retain their 'view' into the original array instead of 
         // having 0 based subscripts. Our prev and next are row relative indices
         // so we have to add the rows startIndex.
         let rowStart = row.indices.startIndex
         
         var cell = prev
         while (end != cell)
         {
            count += row[rowStart + cell]
            cell = (cell + 1) % rowLen
         }
      }
      
      return count;
   }
   
   
   // Caches of objects used in cell processing
   var fRowSlices = [ArraySlice<Float>](repeating: ArraySlice<Float>(), count: 3)
#endif

   var population : Int { return Int(self.fGrid.reduce(0, +)) }
   var fDensity : Float = 0.1
}
