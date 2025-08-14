//
//  LifeView.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

@preconcurrency import Cocoa

/// TODO Needs to be informed when game world resizes to realloc fCellBounds and fLiveCellCache

@MainActor
final public class LifeView : NSView, @preconcurrency CALayerDelegate
{
   init(frame: NSRect, life: GameOfLife)
   {
      fLife = life
      super.init(frame: frame)
   }
   

   public required init?(coder: NSCoder)
   {
      super.init(coder: coder)
   }
   
   
   nonisolated override public func awakeFromNib()
   {
      MainActor.assumeIsolated {
         self.wantsLayer = true
         self.layer?.backgroundColor = fDeadColor
         
         self.initFrameLayer();
         self.initMessageLayer();
         
         self.layer?.sublayers = [ fGenerationLayer, fMessageLayer ]
         
         if let filter = CIFilter(name:"CIGaussianGradient")
         {
            self.layerUsesCoreImageFilters = true
            
            filter.name = "zoomBlur"
            //!!!self.layer?.filters = [filter]
            if let size = self.layer?.frame.size
            {
               self.layer?.setValue(CIVector(x: size.width * 2.0, y: size.height * 2.0), // ???
                                    forKeyPath: "filters.zoomBlur.inputCenter")
               self.layer?.setValue(size.width * 2.0, forKeyPath: "filters.zoomBlur.inputRadius")
            }
            self.layer?.setValue(CIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.5),
                                 forKeyPath: "filters.zoomBlur.inputColor0")
            self.layer?.setValue(CIColor(red: 0.0, green: 0.0, blue: 1.0, alpha: 0.5),
                                 forKeyPath: "filters.zoomBlur.inputColor1")
         }
         self.layer?.delegate = self
      }
   }

   
   public func indexOfCellContainingPoint(loc: NSPoint) -> Int?
   {
      for (index, bounds) in fCellBounds.enumerated()
      {
         if (bounds.contains(loc))
         {
            return index
         }
      }
      return nil
   }
   
   
   private func initFrameLayer()
   {
      fGenerationLayer.font = NSFont(name:"Bauhaus 93", size: 24)
      fGenerationLayer.string = "1900"
      fGenerationLayer.foregroundColor = CGColor(red: 0.969, green: 0.0, blue: 0.153, alpha: 1.0)
      fGenerationLayer.backgroundColor = NSColor.clear.cgColor;
      
      fGenerationLayer.frame.size = CGSize(width: 97, height: 36)
      self.positionGenerationLayerIn(frame: self.frame)
   }
   
   
   private func initMessageLayer()
   {
      fMessageLayer.font = NSFont(name:"Bauhaus 93", size: 24)
      fMessageLayer.alignmentMode = CATextLayerAlignmentMode.center
      fMessageLayer.string = ""
      fMessageLayer.foregroundColor = NSColor.white.cgColor;
      fMessageLayer.backgroundColor = NSColor.clear.cgColor;
      fMessageLayer.frame.size = CGSize(width: 262, height: 36)
      self.positionMessageLayerIn(frame: self.frame)
   }
   
   private func positionGenerationLayerIn(frame: CGRect)
   {
      let border:CGFloat = 10.0
      let y = frame.size.height - (fGenerationLayer.frame.size.height + border)
      fGenerationLayer.frame.origin = CGPoint(x: border, y: y)
   }
   
   
   private func positionMessageLayerIn(frame: CGRect)
   {
      let width = frame.size.width - fMessageLayer.frame.size.width
      fMessageLayer.frame.origin = CGPoint(x: width / 2, y: fMessageLayer.frame.origin.y)
   }


   private func positionSublayersIn(frame: CGRect)
   {
      // I could use CALayoutManager delegate calls
      self.positionGenerationLayerIn(frame: frame)
      self.positionMessageLayerIn(frame: frame)
   }
   
   
   public func redrawCell(atIndex cellIndex: Int)
   {
      self.setNeedsDisplay(fCellBounds[cellIndex])
   }
   
   
   private func CalcCellBounds()
   {
      guard let life = fLife
      else
      {
         return;
      }
      
      fCellBounds.removeAll()
      
      let cellWidth = max(self.frame.size.width / CGFloat(life.width), 1)
      let cellHeight = max(self.frame.size.height / CGFloat(life.height), 1)
      
      var cellBounds = CGRect(x: 0, y: 0, width: cellWidth, height: cellHeight)
      
      for r in 0..<life.height
      {
         for c in 0..<life.width
         {
            cellBounds.origin = CGPoint(x: CGFloat(c) * cellWidth, y: CGFloat(r) * cellHeight)
            fCellBounds.append(cellBounds);
         }
      }
   }
   
   
   // Not called because we define the layer version below.
   override public func draw(_ dirtyRect: NSRect)
   {
      super.draw(dirtyRect)
   }
   
   
   // MARK: - CALAyerDelegate

   public func draw(_ layer: CALayer, in ctx: CGContext)
   {
      guard let life = fLife else { return }
      let world = life.currentWorld
      
      let frameSize = layer.frame.size
      let liveCellRects = computeLiveCellRects(world: world, life: life, frameSize: frameSize)
      
      fRenderer.draw(
         layer: layer,
         context: ctx,
         liveCellRects: liveCellRects,
         frameSize: frameSize,
         gridRows: life.height,
         gridCols: life.width,
         liveColor: fLiveColor,
         inLiveResize: inLiveResize
      )
   }
   
   private func computeLiveCellRects(world: World, life: GameOfLife, frameSize: CGSize) -> [CGRect] {

      return world.fGrid
         .enumerated()
         .compactMap { (index, cellValue) -> CGRect? in
            if (cellValue != 1.0) { return nil }
            
            var cellRect = fCellBounds[index];

            // Inset larger cells
            if cellRect.width > 2.0 && cellRect.height > 2.0 {
               cellRect = cellRect.insetBy(dx: 1.0, dy: 1.0)
            }
            return cellRect
         }
   }
   
   
   // MARK: - Menu handling
   
   /** Store the location the user clicked for use in menu item action. */
   public override func willOpenMenu(_ menu: NSMenu, with event: NSEvent?)
   {
      if let loc = event?.locationInWindow
      {
         self.fContextualMenuPoint = self.convert(loc, from: nil)
      }
   }
   
 
   // MARK: - Member Vars
   
   public override var frame : NSRect
   {
      willSet { self.positionSublayersIn(frame: newValue) }
      didSet { self.CalcCellBounds() }
   }

   public var generation : Any? {
      set { fGenerationLayer.string = newValue }
      get { return fGenerationLayer.string }
   }
   
   public var message : Any? {
      set { fMessageLayer.string = newValue }
      get { return fMessageLayer.string }
   }
   
   public var messageIsHidden : Bool {
      set { fMessageLayer.isHidden = newValue }
      get { return fMessageLayer.isHidden }
   }
   
   public var fContextualMenuPoint : NSPoint?
   
   var fCellBounds = [CGRect]()
   let fRenderer = LifeRenderer()

   var fLife: GameOfLife? = nil { didSet { self.CalcCellBounds() } }
   
   let fGenerationLayer = CATextLayer()
   let fMessageLayer = CATextLayer()

   @IBOutlet var fLiveColor: CGColor! = NSColor.green.cgColor
   @IBOutlet var fDeadColor: CGColor! = NSColor.purple.cgColor
}
