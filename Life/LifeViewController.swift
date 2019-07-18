//
//  ViewController.swift
//  Life
//
//  Created by Jason Bagley on 3/21/16.
//  Copyright © 2016 Jason Bagley. All rights reserved.
//

import Cocoa

class LifeViewController: NSViewController
{
   required init?(coder: NSCoder)
   {
      fGeneration = 0
      fPopulation = 0
      fTickTiming = 1000.0;
      fSpeciesManager = SpeciesManager()

      super.init(coder: coder)
   }
   
   override func viewDidLoad()
   {
      super.viewDidLoad()
      
      // standard rules B3/S23
      let life = GameOfLife(born: [3.0], staysAlive: [2.0, 3.0],
                            initialDensity: 0.18,
                            rows: 128, columns: 128)
      
      self.lifeView.fLife = life
      
      self.lifeView.menu = self.BuildSpeciesMenu()
      
      fGeneration = 1
      fPopulation = life.population

      fFpsLabel?.floatValue = 0;
      fRulesLabel?.stringValue = life.RuleString()
      
      //self.start()
      self.stop()
   }

#if false
   override var representedObject: AnyObject?
   {
      didSet
      {
         // TODO ?
      }
   }
#endif
   
   
   override func mouseUp(with theEvent: NSEvent)
   {
      guard
         let life = self.lifeView.fLife
      else
      {
         return;
      }

      var loc = theEvent.locationInWindow
      loc = self.lifeView.convert(loc, from: nil)
      if let cellIndex = self.lifeView.indexOfCellContainingPoint(loc: loc)
      {
         //!!! Refactor for less 'distance' to action
         let state = life.currentWorld[cellIndex]
         life.currentWorld[cellIndex] = (state != 1.0 ? 1.0 : 0.0)
         self.lifeView.redrawCell(atIndex: cellIndex)
      }
   }

   
   @IBAction func pausePlayWithSender(_ sender: AnyObject?)
   {
      if let timer = fTimer
      {
         if (timer.isValid)
         {
            self.stop()
            return // EARLY EXIT
         }
      }

      self.start()
   }
   
   
   @IBAction func stepWithSender(sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         fPopulation = life.tick()
         self.fGeneration += 1
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func clearWithSender(_ sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.clear()
         fPopulation = life.population;
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func seedWithSender(_ sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.currentWorld.SeedX()
         fGeneration = 1
         fPopulation = life.population;
      
         self.lifeView.needsDisplay = true
      }
   }
   
   
   func start()
   {
      fPlayButton.title = "Pause"
      
      self.lifeView.messageIsHidden = true;
      self.lifeView.needsDisplay = true;
      
      fTimer?.invalidate()
      fTimer = Timer.scheduledTimer(timeInterval: 1.0 / 30.0, target: self,
                                    selector: #selector(Tick),
                                    userInfo: nil, repeats: true)
   }
   
   
   func stop()
   {
      fPlayButton.title = "Play"
      fTimer?.invalidate()
   }
   
   
   @objc func insertSpecies(_ menuItem: NSMenuItem)
   {
      self.insertSpecies(named: menuItem.title)
   }
   
   
   private func insertSpecies(named name: String)
   {
      if let coords = fSpeciesManager.Species(named: name),
         let cellPt = lifeView?.fContextualMenuPoint,
         let life = self.lifeView.fLife
      {
         let rowLength = life.width
         if let rootCell = lifeView.indexOfCellContainingPoint(loc: cellPt)
         {
            // Iterating two values at a time, because they are x,y pairs in a flat array
            for i in 0..<coords.count / 2
            {
               let d = coords[i * 2] + coords[i * 2 + 1] * rowLength 
               let cellIndex = (rootCell + d) % life.count
               life.currentWorld[cellIndex] = 1.0
               self.lifeView.redrawCell(atIndex: cellIndex)
            }
         }
         self.lifeView.needsDisplay = true
      }
   }
   
   private func BuildSpeciesMenu() -> NSMenu?
   {
      if let names = fSpeciesManager.names
      {
         let menu = NSMenu(title: "Species")
         menu.autoenablesItems = false
         for name in names.sorted()
         {
            let menuItem = NSMenuItem(title: name,
                                      action: #selector(insertSpecies(_:)),
                                      keyEquivalent: "")
            menuItem.target = self
            menu.addItem(menuItem)
         }
         return menu
      }
      return nil
   }

   
   @objc func Tick()
   {
      guard
         let life = self.lifeView.fLife
      else
      {
         // No life view.
         return;
      }
      
      let started = NSDate().timeIntervalSince1970

      fPopulation = life.tick()
      
      let ended = NSDate().timeIntervalSince1970
      fTickTiming = 0.09 * fTickTiming + 0.91 * (ended - started)

      if (life.reachedStasis())
      {
         self.stop()
      
         self.lifeView.message = "Reached Stasis: \(fGeneration)"
         self.lifeView.messageIsHidden = false;
         fGeneration = 1
         self.lifeView.needsDisplay = true;

         return;
      }
      
      DispatchQueue.main.asyncAfter(deadline: DispatchTime.now())
      { () -> Void in
         self.lifeView.needsDisplay = true
         
         // This has a side effect of setting the fGen label text
         self.fGeneration += 1
         
         if (self.fTickTiming.isNormal)
         {
            self.fFpsLabel?.intValue = Int32(1.0 / self.fTickTiming);
         }
      }
   }

   var fGeneration: Int {
      willSet(generation) { self.lifeView?.generation = "\(generation)" }
   }
   var fPopulation: Int {
      didSet { fPopLabel?.stringValue = "Pop: \(fPopulation)" }
   }

   @IBOutlet var lifeView: LifeView! = nil
   @IBOutlet var fPopLabel: NSTextField?
   @IBOutlet weak var fPlayButton: NSButton!
   @IBOutlet weak var fStepButton: NSButton!
   @IBOutlet var fFpsLabel: NSTextField?
   @IBOutlet var fRulesLabel: NSTextField?
   
   var fTimer: Timer?   
   var fTickTiming: TimeInterval;
   var fSpeciesManager: SpeciesManager;
}

