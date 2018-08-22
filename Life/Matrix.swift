//
//  Matrix.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Foundation

/**
 * An NxM matrix of floating point values.
 *
 * Values are stored in an array, accessible as fGrid.
 */
public class Matrix
{
   let fRows: Int
   let fCols: Int
   var fGrid: [Float]
   var length: Int { return fGrid.count }
   
   init(rows: Int, cols: Int)
   {
      fRows = rows
      fCols = cols
      fGrid = [Float](repeating: 0, count: rows * cols)
   }
   
   subscript(row: Int, col: Int) -> Float
   {
      get { return fGrid[self.ValidatedIndex(row, col)] }
      set { fGrid[self.ValidatedIndex(row, col)] = newValue }
   }
   
   subscript(index: Int) -> Float
   {
      get { return fGrid[index] }
      set { fGrid[index] = newValue }
   }
   
   /*final*/ func forEach(body: (_ value: Float) -> Void)
   {
      fGrid.forEach(body)
   }
   
   private func ValidatedIndex(_ row: Int, _ col: Int) -> Int
   {
      let i = row * fCols + col
      assert(i < self.length, "Invalid subscripts, row \(row), column \(col) = \(i), where grid length is \(self.length).")
      return i
   }
}
