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
                                       initialDensity: 0.2,
                                       rows: 128, columns: 128 * 2)
      
      self.fGenLabel?.wantsLayer = true
      self.fGenLabel?.layer?.shadowOffset = NSMakeSize(-3, 4)
      self.fGenLabel?.layer?.shadowOpacity = 0.4
      
      self.fStasisLabel?.wantsLayer = true
      self.fStasisLabel?.layer?.shadowOffset = NSMakeSize(-3, 4)
      self.fStasisLabel?.layer?.shadowOpacity = 0.5
      
      fGeneration = 1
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
      if (self.lifeView.fLife!.reachedStasis())
      {
         self.seed(self)
      }
      else
      {
         self.Tick()
      }
   }

   
   @IBAction func seed(sender: AnyObject?)
   {
      self.lifeView.fLife!.currentWorld.Seed()
      self.lifeView.needsDisplay = true
      fGeneration = 1
      
      self.start()
   }
   
   
   func start()
   {
      fGenLabel?.hidden = false;
      fStasisLabel.hidden = true;
 
      fTimer?.invalidate()
      fTimer = NSTimer.scheduledTimerWithTimeInterval(1.0 / 60.0, target: self,
                                                      selector: #selector(Tick),
                                                      userInfo: nil, repeats: true)
   }
   
   
   func stop()
   {
      fTimer?.invalidate()
   }
   
   
   func Tick()
   {
      let started = NSDate().timeIntervalSince1970
      
      self.lifeView.fLife!.tick()
      
      let ended = NSDate().timeIntervalSince1970

      if (self.lifeView.fLife!.reachedStasis())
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
      }
   }

   var fGeneration: Int {
      didSet { fGenLabel?.stringValue = "\(fGeneration)" }
   }
   
   @IBOutlet var lifeView: LifeView!
   @IBOutlet var fGenLabel: NSTextField?
   @IBOutlet var fStasisLabel: NSTextField!
   
   var fTimer: NSTimer?
   
   var fTickTiming = [NSTimeInterval]()
}

