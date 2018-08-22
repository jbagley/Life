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
      fTickTiming = 1000.0;
      super.init(coder: coder)
   }
   
   override func viewDidLoad()
   {
      super.viewDidLoad()
      
      self.lifeView.fLife = GameOfLife(born: [3.0], staysAlive: [2.0, 3.0],
                                       initialDensity: 0.11,
                                       rows: 1024, columns: 1024)
      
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
      
      /*if (life.reachedStasis())
      {
         self.seed(self)
      }
      else
      {*/
         var loc = theEvent.locationInWindow
         loc = self.lifeView.convert(loc, from: nil)
         if let cellIndex = self.lifeView.indexOfCellContainingPoint(loc: loc)
         {
            //!!! Refactor for less 'distance' to action
            let state = life.currentWorld[cellIndex]
            life.currentWorld[cellIndex] = (state != 1.0 ? 1.0 : 0.0)
            self.lifeView.redrawCell(atIndex: cellIndex)
         }
      //}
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
   
   @IBAction func step(sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.tick()
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func clearWithSender(_ sender: AnyObject?)
   {
      if let life = self.lifeView.fLife
      {
         life.clear()
         self.lifeView.needsDisplay = true
      }
   }
   
   
   @IBAction func seedWithSender(_ sender: AnyObject?)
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
      
      fGenLabel?.isHidden = false;
      fStasisLabel.isHidden = true;
 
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

      life.tick()
      
      let ended = NSDate().timeIntervalSince1970
      fTickTiming = 0.09 * fTickTiming + 0.91 * (ended - started)

      if (life.reachedStasis())
      {
         fStasisLabel.stringValue = "Reached Stasis: \(fGeneration)"
         fStasisLabel.isHidden = false;
         fGenLabel?.isHidden = true;

         self.stop()
         fGeneration = 1
         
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
      didSet { fGenLabel?.stringValue = "\(fGeneration)" }
   }
   
   @IBOutlet var lifeView: LifeView!
   @IBOutlet var fGenLabel: NSTextField?
   @IBOutlet var fStasisLabel: NSTextField!
   @IBOutlet weak var fPlayButton: NSButton!
   @IBOutlet var fFpsLabel: NSTextField?
   
   var fTimer: Timer?
   
   var fTickTiming: TimeInterval;
}

