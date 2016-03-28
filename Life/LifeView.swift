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
      fCellImage = nil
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
      // Clear image caches
      fCellImage = nil
      fBordersImage = nil
      
      fCellBounds.removeAll()
      
      let border: CGFloat = 2.0
      
      let cellWidth = max(self.frame.size.width / CGFloat(fLife!.width), 1)
      let cellHeight = max(self.frame.size.height / CGFloat(fLife!.height), 1)
      
      var cellBounds = CGRectMake(border, border, cellWidth - border, cellHeight - border)
      
      for r in 0..<fLife!.height
      {
         for c in 0..<fLife!.width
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
      if (self.inLiveResize)
      {
         self.CacheCellBounds()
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

      #if true
         
         CGContextSetFillColorWithColor(ctx, fLiveColor)
         CGContextFillRects(ctx, &fLiveCellCache, fLiveCellCache.count)
         
         if (fCellBounds[0].size.width > 8 && fCellBounds[0].size.height > 8)
         {
            for bounds in fCellBounds
            {
               CGContextStrokeRect(ctx, CGRectInset(bounds, 1, 1))
            }
         }
         
      #else

         let cacheCell = fCellImage ?? CGLayerCreateWithContext(ctx, fCellBounds[0].size, nil)
         if (fCellImage !== cacheCell)
         {
            let cacheCtx = CGLayerGetContext(cacheCell)
            CGContextSetFillColorWithColor(cacheCtx, fLiveColor)
            CGContextFillRect(cacheCtx, fCellBounds[0]);
            fCellImage = cacheCell
         }

         for rect in fLiveCellCache
         {
            CGContextDrawLayerAtPoint(ctx, rect.origin, cacheCell)
         }
         
         if (fCellBounds[0].size.width > 8 && fCellBounds[0].size.height > 8)
         {
            let cachedBorders = fBordersImage ?? CGLayerCreateWithContext(ctx, self.frame.size, nil)
            if (fBordersImage !== cachedBorders)
            {
               let cacheCtx = CGLayerGetContext(cachedBorders)
               for bounds in fCellBounds
               {
                  CGContextStrokeRect(cacheCtx, CGRectInset(bounds, 1, 1))
               }
               fBordersImage = cachedBorders
            }
            
            CGContextDrawLayerAtPoint(ctx, CGPointZero, cachedBorders)
         }
         
      #endif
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
   
   var fCellBounds: [CGRect]
   var fLiveCellCache: [CGRect] // not always valid, kept to prevent allocation in drawLayer
   
   var fCellImage: CGLayer?
   var fBordersImage: CGLayer?
   var fLife: GameOfLife? = nil

   
   @IBOutlet var fLiveColor: CGColor! = NSColor.brownColor().CGColor
   @IBOutlet var fDeadColor: CGColor! = NSColor.cyanColor().CGColor
}
