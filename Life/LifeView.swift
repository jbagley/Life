//
//  LifeView.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Cocoa

/// TODO Needs to be informed when game world resizes to realloc fCellBounds and fLiveCellCache

final public class LifeView : NSView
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
      self.CalcCellBounds()
      
      self.wantsLayer = true
      self.layer?.backgroundColor = fDeadColor
   }
   
   
   public func indexOfCellContainingPoint(loc: NSPoint) -> Int?
   {
      let cgLoc = NSPointToCGPoint(loc)
      for (i, b) in fCellBounds.enumerate()
      {
         if (CGRectContainsPoint(b, cgLoc))
         {
            return i
         }
      }
      return nil
   }
   
   
   public func redrawCellAtIndex(cellIndex: Int)
   {
      self.setNeedsDisplayInRect(NSRectFromCGRect(fCellBounds[cellIndex]))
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
      
      var cellBounds = CGRectMake(border, border, cellWidth - border, cellHeight - border)
      
      for r in 0..<life.height
      {
         for c in 0..<life.width
         {
            cellBounds.origin = CGPointMake(CGFloat(c) * cellWidth + border, CGFloat(r) * cellHeight + border)
            fCellBounds.append(cellBounds);
         }
      }
         
   }
   
   
   override public func drawRect(dirtyRect: NSRect)
   {
      super.drawRect(dirtyRect)
   }
   
   
   override public func drawLayer(layer: CALayer, inContext ctx: CGContext)
   {
      let start = NSDate().timeIntervalSince1970
      
      if (self.inLiveResize)
      {
         self.CalcCellBounds()
      }

      let world = self.fLife!.currentWorld
      
      // Cache live cell bounds, dead cells are background color
      fLiveCellCache.removeAll()
      for (index, val) in world.fGrid.enumerate()
      {
         if (1.0 == val)
         {
            fLiveCellCache.append(fCellBounds[index])
         }
      }

      CGContextSetFillColorWithColor(ctx, fLiveColor)
      CGContextFillRects(ctx, &fLiveCellCache, fLiveCellCache.count)
      
      if (fCellBounds[0].size.width > 8 && fCellBounds[0].size.height > 8)
      {
         CGContextSetStrokeColorWithColor(ctx, NSColor.grayColor().CGColor)
         for bounds in fCellBounds
         {
            CGContextStrokeRect(ctx, bounds)
         }
      }
      
      let end = NSDate().timeIntervalSince1970
      fSecondsPerFrame = fSmoothingWeight * fSecondsPerFrame + (1.0 - fSmoothingWeight) * Float(end - start);
   }
   
   
   override public var frame: NSRect { didSet { self.CalcCellBounds() } }
   
   public var secondsPerFrame: Float { get { return fSecondsPerFrame; } }
   
   
   var fCellBounds: [CGRect]
   var fLiveCellCache: [CGRect] // not always valid, kept to prevent allocation in drawLayer

   var fLife: GameOfLife? = nil
   var fSecondsPerFrame : Float = 0.0
   let fSmoothingWeight : Float = 0.9
   
   @IBOutlet var fLiveColor: CGColor! = NSColor.whiteColor().CGColor
   @IBOutlet var fDeadColor: CGColor! = NSColor.blackColor().CGColor
}
