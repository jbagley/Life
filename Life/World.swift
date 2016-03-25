//
//  World.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Foundation


public final class World : Matrix
{
   override init(rows: Int, cols: Int)
   {
      assert(rows > 2, "World must have more than two rows.")
      assert(cols > 2, "World must have more than two columns.")
      
      super.init(rows: rows, cols: cols)
   }
   
   
   func RandomLiveOrDie(density: Float) -> Float
   {
      let randVal: Float = Float(arc4random()) / Float(RAND_MAX)
      return (randVal < density) ? 1 : 0
   }
   
   
   func Seed(density: Float = 0.2)
   {
      fGrid = fGrid.map { _ in return self.RandomLiveOrDie(density) }
   }
   
   
   func Row(r: Int) -> ArraySlice<Float>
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
   func ProcessCells(closure: (row: Int, col: Int, neighborhood: Matrix) -> Void)
   {
      fRowSlices[0] = self.Row(fRows - 1)
      fRowSlices[1] = self.Row(0)
      fRowSlices[2] = self.Row(1)
      
      var nextRowIndex = 1

      for r in 0..<fRows
      {
         var prevCol = fCols - 1
         for c in 0..<fCols
         {
            let nextCol = (c + 1) % fCols

            self.GatherNeighbors(prev: prevCol, next: nextCol,
                                 rowSlices: fRowSlices, rowLen: fCols,
                                 neighbors: &fNeighborhood)
            
            prevCol = c // update this here, so we call closure last for tail call elimination?
            
            closure(row: r, col: c, neighborhood: fNeighborhood)
         }
         
         nextRowIndex = (nextRowIndex + 1) % fRows
         fRowSlices.removeAtIndex(0)
         fRowSlices.append(self.Row(nextRowIndex))
      }
   }
   
   
   /**
    * @param prev The first column index to include; may be greater than next in
    *             which case the index will wrap back to the start of the line.
    * @param next The final column index to include which may be less than prev
    * @returns Array of the values of the three rows from prev to next, wrapping.
    */
   private func GatherNeighbors(prev prev: Int, next: Int, rowSlices: [ArraySlice<Float>],
                             rowLen: Int, inout neighbors: Matrix)
   {
      assert(prev != next, "Invalid column range passed to gather neighbors, column \(prev) to \(next).")

      let end = (next + 1) % rowLen
      
      var n = 0 // Used for direct indexing on the neighborhood Matrix instead of row,col
      for row in rowSlices
      {
         // ArraySlices retain their 'view' into the original array instead of 
         // having 0 based subscripts. Our prev and next are row relative indices
         // so we have to add the rows startIndex.
         let rowStart = row.indices.startIndex
         var start = prev
         
         while (start != end)
         {
            neighbors[n] = row[rowStart + start]
            n += 1
            start = (start + 1) % rowLen
         }
      }
   }
   
   
   // Caches of objects used in cell processing
   var fRowSlices = [ArraySlice<Float>](count: 3, repeatedValue: ArraySlice<Float>())
   var fNeighborhood = Matrix(rows: 3, cols: 3)
#endif

}
