//
//  LifeFile.swift
//  Life
//
//  Created by Jason Bagley on 8/29/18.
//  Copyright © 2018 Jason Bagley. All rights reserved.
//

import Foundation

/** http://psoup.math.wisc.edu/mcell/ca_files_formats.html#Life%201.05 */

final public class LifeFile
{
   enum FormatError : Error
   {
      case missingHeader
      case invalidVersion // only 1.06 supported
   }


   public init(fileUrl: URL) throws
   {
      do
      {
         let contents = try String(contentsOf: fileUrl, encoding: .utf8)
         let splits = contents.components(separatedBy: CharacterSet.whitespacesAndNewlines)
         if (splits[0] != "#Life")
         {
            throw FormatError.missingHeader
         }
         if (splits[1] != "1.06")
         {
            throw FormatError.invalidVersion
         }
         fCoordinates = splits[2...].compactMap { s in return Int(s) }
      }
      catch
      {
         print("Error: Failed to open life file \(fileUrl): \(error)")
         fCoordinates = []
      }
   }


   public convenience init?(path: String) throws
   {
      try? self.init(fileUrl: URL(fileURLWithPath:path))
   }

   
   public class func IsLifeFilename(_ filename: String) -> Bool
   {
      return filename.hasSuffix(".lif") || filename.hasSuffix(".life")
   }


   /** x,y coordinate pairs in a simple array */
   public var coordinates : [Int] { get { return fCoordinates } }

   private var fCoordinates : [Int]
}
