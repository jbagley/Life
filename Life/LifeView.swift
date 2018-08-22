//
//  LifeView.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Cocoa

/// TODO Needs to be informed when game world resizes to realloc fCellBounds and fLiveCellCache

final public class LifeView : NSView, CALayerDelegate
{
   init(frame: NSRect, life: GameOfLife)
   {
      fLife = life
      fCellBounds = [NSRect]()
      fCellBounds.reserveCapacity(fLife!.currentWorld.length)
      fLiveCellCache = [CGRect]()
      fLiveCellCache.reserveCapacity(fLife!.currentWorld.length)
      
      super.init(frame: frame)
   
      self.CalcCellBounds()
   }
   

   public required init?(coder: NSCoder)
   {
      fCellBounds = [NSRect]()
      fLiveCellCache = [CGRect]()
      
      super.init(coder: coder)
   }
   
   
   override public func awakeFromNib()
   {
      self.wantsLayer = true
      self.layer?.backgroundColor = fDeadColor
      self.layer?.delegate = self
   }
   
   
   public func indexOfCellContainingPoint(loc: NSPoint) -> Int?
   {
      let cgLoc = NSPointToCGPoint(loc)
      for (i, b) in fCellBounds.enumerated()
      {
         if (b.contains(cgLoc))
         {
            return i
         }
      }
      return nil
   }
   
   
   public func redrawCell(atIndex cellIndex: Int)
   {
      self.setNeedsDisplay(NSRectFromCGRect(fCellBounds[cellIndex]))
   }
   
   
   private func CalcCellBounds()
   {
      guard let life = fLife
      else
      {
         return;
      }
      
      fCellBounds.removeAll()
      
      let border: CGFloat = 2.0
 
      let cellWidth = max(self.frame.size.width / CGFloat(life.width), 1)
      let cellHeight = max(self.frame.size.height / CGFloat(life.height), 1)
      
      var cellBounds = CGRect(x: border, y: border, width: cellWidth - border, height: cellHeight - border)
      
      for r in 0..<life.height
      {
         for c in 0..<life.width
         {
            cellBounds.origin = CGPoint(x: CGFloat(c) * cellWidth + border, y: CGFloat(r) * cellHeight + border)
            fCellBounds.append(cellBounds);
         }
      }
         
   }
   
   
   override public func draw(_ dirtyRect: NSRect)
   {
      super.draw(dirtyRect)
   }
   
   
   // MARK: - CALAyerDelegate

   public func draw(_ layer: CALayer, in ctx: CGContext)
   {
      if (self.inLiveResize)
      {
         self.CalcCellBounds()
      }

      let world = self.fLife!.currentWorld
      
      // Cache live cell bounds, dead cells are background color
      fLiveCellCache.removeAll()
      for (index, val) in world.fGrid.enumerated()
      {
         if (1.0 == val && index < fCellBounds.count)
         {
            fLiveCellCache.append(fCellBounds[index])
         }
      }

      ctx.setFillColor(fLiveColor)
      ctx.fill(fLiveCellCache)
      
      if (fCellBounds[0].size.width > 8 && fCellBounds[0].size.height > 8)
      {
         ctx.setStrokeColor(NSColor.gray.cgColor)
         for bounds in fCellBounds
         {
            ctx.stroke(bounds)
         }
      }
   }
   
   // MARK: - Member Vars
   
   override public var frame: NSRect { didSet { self.CalcCellBounds() } }

   var fCellBounds: [CGRect]
   var fLiveCellCache: [CGRect] // not always valid, kept to prevent allocation in drawLayer

   var fLife: GameOfLife? = nil
   {
      didSet
      {
         self.CalcCellBounds();
      }
   }
   
   @IBOutlet var fLiveColor: CGColor! = NSColor.green.cgColor
   @IBOutlet var fDeadColor: CGColor! = NSColor.purple.cgColor
}
