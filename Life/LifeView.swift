//
//  LifeView.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Cocoa

/// TODO Needs to be informed when game world resizes to realloc fCellBounds and fLiveCellCache

public class LifeView : NSView
{
   init(frame: NSRect, life: GameOfLife)
   {
      fLife = life
      fCellBounds = [NSRect]()
      fCellBounds.reserveCapacity(fLife!.currentWorld.length)
      fLiveCellCache = [CGRect]()
      fLiveCellCache.reserveCapacity(fLife!.currentWorld.length)
      
      super.init(frame: frame)
      
      self.CacheCellBounds()
   }
   

   public required init?(coder: NSCoder)
   {
      fCellBounds = [NSRect]()
      fLiveCellCache = [CGRect]()
      
      super.init(coder: coder)
   }
   
   
   override public func awakeFromNib()
   {
      self.CacheCellBounds()
      
      self.wantsLayer = true
      self.layer?.backgroundColor = fDeadColor
   }
   
   
   private func CacheCellBounds()
   {
      fCellBounds.removeAll()
      
      let border: CGFloat = 1.0

      let cellWidth = self.frame.size.width / CGFloat(
         fLife!.width)
      let cellHeight = self.frame.size.height / CGFloat(fLife!.height)
      
      var cellBounds = NSMakeRect(border, border, cellWidth - border, cellHeight - border)
      
      for r in 0..<fLife!.height
      {
         for c in 0..<fLife!.width
         {
            cellBounds.origin = NSMakePoint(CGFloat(c) * cellWidth + border, CGFloat(r) * cellHeight + border)
            fCellBounds.append(cellBounds);
         }
      }
   }
   
   
   override public func drawRect(dirtyRect: NSRect)
   {
      super.drawRect(dirtyRect)
   }
   
   /// TODO This spends most of its time in fillrect. Try using a CGLayer to draw the live cells
   override public func drawLayer(layer: CALayer, inContext ctx: CGContext)
   {
      if (self.inLiveResize)
      {
         self.CacheCellBounds()
      }
      
      CGContextSetAllowsAntialiasing(ctx, true)
      CGContextSetFillColorWithColor(ctx, fLiveColor)
      
      let world = self.fLife!.currentWorld
      
      // Cache live cell bounds, dead cells are background color.
      fLiveCellCache.removeAll()
      for (index, val) in world.fGrid.enumerate()
      {
         if (1.0 == val)
         {
            fLiveCellCache.append(NSRectToCGRect(fCellBounds[index]))
         }
      }
      
      if (fCellBounds[0].size.width <= 8 || fCellBounds[0].size.height <= 8)
      {
         for cellBounds in fLiveCellCache
         {
            CGContextFillRect(ctx, cellBounds)
         }
      }
      else // Draw border with cell
      {
         CGContextSetStrokeColorWithColor(ctx, NSColor.blackColor().CGColor)
         
         for cellBounds in fLiveCellCache
         {
            CGContextFillRect(ctx, cellBounds)
         }
         
         for cellBounds in fCellBounds
         {
            CGContextStrokeRect(ctx, CGRectInset(cellBounds, 1.0, 1.0))
         }
      }
   }

   
   override public func viewDidEndLiveResize()
   {
      self.CacheCellBounds()
      self.needsDisplay = true
   }
   
   override public var frame: NSRect
   {
      set { super.frame = newValue; self.CacheCellBounds() }
      get { return super.frame }
   }
   
   var fCellBounds: [NSRect]
   var fLiveCellCache: [CGRect]
   
   var fLife: GameOfLife? = nil
   
   @IBOutlet var fLiveColor: CGColor! = NSColor.greenColor().CGColor
   @IBOutlet var fDeadColor: CGColor! = NSColor.cyanColor().CGColor
}
