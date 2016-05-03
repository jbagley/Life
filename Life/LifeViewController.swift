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
      lifeView = nil
      fGeneration = 1
      super.init(coder: coder)
   }
   
   override func viewDidLoad()
   {
      super.viewDidLoad()
      
      self.lifeView.fLife = GameOfLife(born: [3.0], staysAlive: [2.0, 3.0],
                                       initialDensity: 0.1,
                                       rows: 64, columns: 64)
      
      self.fGenLabel?.wantsLayer = true
      /*self.fGenLabel?.layer?.shadowOffset = NSMakeSize(-3, 4)
      self.fGenLabel?.layer?.shadowOpacity = 0.4*/
      
      self.fStasisLabel?.wantsLayer = true
      /*self.fStasisLabel?.layer?.shadowOffset = NSMakeSize(-3, 4)
      self.fStasisLabel?.layer?.shadowOpacity = 0.5*/
      
      fGeneration = 1
      
      fFpsLabel?.floatValue = 0;
      
      self.start()
   }

   override var representedObject: AnyObject?
   {
      didSet
      {
         // TODO ?
      }
   }
   
   
   override func mouseUp(theEvent: NSEvent)
   {
      guard
         let life = self.lifeView.fLife
      else
      {
         return;
      }
      
      /*if (life.reachedStasis())
      {
         self.seed(self)
      }
      else
      {*/
         var loc = theEvent.locationInWindow
         loc = self.lifeView.convertPoint(loc, fromView: nil)
         if let cellIndex = self.lifeView.indexOfCellContainingPoint(loc)
         {
            //!!! Refactor for less 'distance' to action
            let state = life.currentWorld[cellIndex]
            life.currentWorld[cellIndex] = (state != 1.0 ? 1.0 : 0.0)
            self.lifeView.redrawCellAtIndex(cellIndex)
         }
      //}
   }

   
   @IBAction func pausePlay(sender: AnyObject?)
   {
      if let timer = fTimer
      {
         if (timer.valid)
         {
            self.stop()
            return // EARLY EXIT
         }
      }

      self.start()
   }
   
   @IBAction func step(sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.tick()
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func clear(sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.clear()
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func seed(sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.currentWorld.Seed()
         self.lifeView.needsDisplay = true
         fGeneration = 1
      
         self.start()
      }
   }
   
   
   func start()
   {
      fPlayButton.title = "Pause"
      
      fGenLabel?.hidden = false;
      fStasisLabel.hidden = true;
 
      fTimer?.invalidate()
      fTimer = NSTimer.scheduledTimerWithTimeInterval(1.0 / 30.0, target: self,
                                                      selector: #selector(Tick),
                                                      userInfo: nil, repeats: true)
   }
   
   
   func stop()
   {
      fPlayButton.title = "Play"
      fTimer?.invalidate()
   }
   
   
   func Tick()
   {
      guard
         let life = self.lifeView.fLife
      else
      {
         return;
      }
      
      let started = NSDate().timeIntervalSince1970

      life.tick()
      
      let ended = NSDate().timeIntervalSince1970

      if (life.reachedStasis())
      {
         fStasisLabel.stringValue = "Reached Stasis: \(fGeneration)"
         fStasisLabel.hidden = false;
         fGenLabel?.hidden = true;

         self.stop()
         fGeneration = 1
         
         return;
      }
      
      fTickTiming.append(ended - started)
      if (100 == fTickTiming.count)
      {
         var sum: NSTimeInterval = 0
         for delta in fTickTiming
         {
            sum += delta
         }
         print("Avg tick time in 100 generations \(sum / Double(fTickTiming.count))")
         fTickTiming.removeAll()
      }
      
      dispatch_after(DISPATCH_TIME_NOW, dispatch_get_main_queue())
      { () -> Void in
         self.lifeView.needsDisplay = true
         
         // This has a side effect of setting the fGen label text
         self.fGeneration += 1
         
         if (self.lifeView.secondsPerFrame.isNormal)
         {
            self.fFpsLabel?.intValue = Int32(1.0 / self.lifeView.secondsPerFrame);
         }
      }
   }

   var fGeneration: Int {
      didSet { fGenLabel?.stringValue = "\(fGeneration)" }
   }
   
   @IBOutlet var lifeView: LifeView!
   @IBOutlet var fGenLabel: NSTextField?
   @IBOutlet var fStasisLabel: NSTextField!
   @IBOutlet weak var fPlayButton: NSButton!
   @IBOutlet var fFpsLabel: NSTextField?
   
   var fTimer: NSTimer?
   
   var fTickTiming = [NSTimeInterval]()
}

