//
//  WorldTests.swift
//  Life
//
//  Created by Jason Bagley on 3/22/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import XCTest
@testable import Life

class WorldTests: XCTestCase
{
   override func setUp() {
      super.setUp()
      // Put setup code here. This method is called before the invocation of each test method in the class.
   }
   
   override func tearDown() {
      // Put teardown code here. This method is called after the invocation of each test method in the class.
      super.tearDown()
   }
   
   func testLength()
   {
      let m = 13
      let n = 44
      
      let w = World(rows: m, cols: n)
      XCTAssert(w.length == (m * n))
   }
   
   func testSubscripts()
   {
      let m = 4
      let n = 5
      
      let w = World(rows: m, cols: n)

      // Initialize
      var i: Float = 0.0
      for r in 0..<m
      {
         for c in 0..<n
         {
            w[r, c] = i
            XCTAssert(w[r, c] == i, "Failed to set world cell value with m,n subscript")
            i += 1.0
         }
      }
      
      for index in 0..<w.length
      {
         XCTAssert(w[index] == Float(index), "direct index subscript retrieved unexpected value.")
         w[index] = Float(-index)
         XCTAssert(w[index] == Float(-index), "Failed to set world cell vlaue with direct index subscript.")
      }
   }
   
#if false
   func testGatherNeighborhood()
   {
      let m = 4
      let n = 4
      
      let w = World(rows: m, cols: n)

      // Initialize
      var i: Float = 0.0
      for r in 0..<m
      {
         for c in 0..<n
         {
            w[r, c] = i
            XCTAssert(w[r, c] == i, "Failed to set world cell value with m,n subscript")
            i += 1.0
         }
      }
      
      var nbrs = Matrix(rows: 3, cols: 3)
      
      // Get neighbors of [0, 0] from a 4x4 matrix where we initialized the
      // values to the direct index of the cell.
      let rows = [ w.Row(m - 1), w.Row(0), w.Row(1) ]
      w.GatherNeighbors(prev: n - 1, next: 1, rowSlices: rows, rowLen: n, neighbors: &nbrs)
     
      let expected = [ 15.0, 12.0, 13.0, 3.0, 0.0, 1.0, 7.0, 4.0, 5.0 ]
      
      XCTAssert(nbrs.fGrid == expected, "Failed to gather expected neighbors")
   }
#endif
   
   func testProcessCells()
   {
      let m = 4
      let n = 4
      
      let w = World(rows: m, cols: n)
      w.fGrid = [Float](repeating: 1.0, count: w.fGrid.count)
  
      // Initialize
      var i: Float = 0.0
      for r in 0..<m
      {
         for c in 0..<n
         {
            w[r, c] = i
            XCTAssert(w[r, c] == i, "Failed to set world cell value with m,n subscript")
            i += 1.0
         }
      }

   }
}
