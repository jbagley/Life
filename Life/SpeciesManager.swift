//
//  SpeciesManager.swift
//  Life
//
//  Created by Jason Bagley on 8/30/18.
//  Copyright © 2018 Jason Bagley. All rights reserved.
//

import Foundation

/**
 * Read .lif or .life files using the file names as names of species.
 *
 * Species are kept as a name mapped to a list of coordinates for living cells.
 */
public class SpeciesManager
{
   /** Initialize with .lif files in the bundle's resources' species directory */
   public convenience init()
   {
      self.init(URL(fileURLWithPath: Bundle.main.resourcePath!))
   }
   
   
   public required init(_ directory: URL)
   {
      fSpecies = [:]
      
      do
      {
         let urls = try FileManager.default.contentsOfDirectory(at: directory,
                                                                includingPropertiesForKeys: [],
                                                                options: .skipsHiddenFiles)
         for fileUrl in urls
         {
            self.ReadSpeciesFile(fileUrl)
         }
      }
      catch
      {
         print("Failed to read species files: \(error)")
      }
   }

   
   public func Species(named name: String) -> [Int]?
   {
      return fSpecies[name]
   }
   
   
   private func ReadSpeciesFile(_ fileUrl: URL)
   {
      let filename = fileUrl.pathComponents.last!
      let name = String(filename.split(separator: ".").first!) // drop the file extension
      if (LifeFile.IsLifeFilename(filename))
      {
         do
         {
            fSpecies[name] = try LifeFile(fileUrl: fileUrl).coordinates;
         }
         catch let formatError as LifeFile.FormatError
         {
            print("Error: Bad Life file format, \(name): \(formatError)")
         }
         catch
         {
            print("Error: Failed to read Life file: \(error)")
         }
      }
      else if (RleFile.IsRleFilename(filename))
      {
         do
         {
            fSpecies[name] = try RleFile(fileUrl: fileUrl).coordinates;
         }
         catch let formatError as RleFile.FormatError
         {
            print("Error: Bad RLE file format, \(filename): \(formatError)")
         }
         catch
         {
            print("Error: Failed to read RLE file: \(error)")
         }
      }
     
   }
   
   public var names: [String]?
   {
      get { return fSpecies.keys.compactMap { name in return name } }
   }
   
   private var fSpecies: [String: [Int]]
}
