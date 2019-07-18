//
//  RleFile.swift
//  Life
//
//  Created by Jason Bagley on 8/31/18.
//  Copyright © 2018 Jason Bagley. All rights reserved.
//

import Foundation

public class RleFile
{
   enum FormatError : Error
   {
      case badHeader
      case invalidVersion
   }
   
   public init(fileUrl: URL) throws
   {
      fWidth = 0
      fHeight = 0
      fRule = "B3/S23"
      fParser = PatternParser()
      let contents = try String(contentsOf: fileUrl, encoding: .utf8)
      try self.Parse(contents)
   }
   
   
   public convenience init?(path: String) throws
   {
      try? self.init(fileUrl: URL(fileURLWithPath: path))
   }
   
   
   public class func IsRleFilename(_ filename: String) -> Bool
   {
      return (filename.hasSuffix(".rle") || filename.hasSuffix(".RLE"))
   }
   
   
   func Parse(_ contents: String) throws
   {
      for line in contents.split(separator: "\n") // should handle all line endings \r \c\n \n
      {
         if (line.starts(with: "x"))
         {
            do
            {
               try self.ParseHeader(line)
            }
            catch
            {
               throw error
            }
         }
         else if (line.starts(with: "#"))
         {
            print(line)
         }
         else
         {
            fParser.ParseLine(line)
         }
      }
   }
   

   func ParseHeader(_ line: Substring) throws
   {
      // header line: x = m, y = n, [rule = b/s]
      let parts = line.split(separator: ",")
      if (parts.count < 2 || parts.count > 3)
      {
         throw FormatError.badHeader
      }
      fWidth = Int(parts[0].split(separator: "=")[1].trimmingCharacters(in: .whitespaces))!
      fHeight = Int(parts[1].split(separator: "=")[1].trimmingCharacters(in: .whitespaces))!
      if (parts.count > 2)
      {
         fRule = String(parts[2].split(separator: "=")[1].trimmingCharacters(in: .whitespaces))
      }
   }
   
   /** x,y coordinate pairs in a simple array */
   public var coordinates : [Int] { return fParser.coordinates }

   private var fParser : PatternParser
   private var fRule : String
   private var fWidth : Int
   private var fHeight : Int
}


private class PatternParser
{
   public func ParseLine(_ line: Substring)
   {
      let cellsAndBreaks = CharacterSet(charactersIn:"ob$!")
      let scanner = Scanner(string:(fRemainder + String(line)))
      
      while !scanner.isAtEnd
      {
         var length : Int = 1
         if (!scanner.scanInt(&length))
         {
            length = 1
         }
         
         var states : NSString?
         if (scanner.scanCharacters(from: cellsAndBreaks, into: &states))
         {
            for c in states! as String
            {
               if (c == "o" || c == "b")
               {
                  self.AddCell(withState: c, count: length)
                  length = 1;
               }
               else if (c == "$")
               {
                  fRow += 1
                  fCol = 0
               }
               else if (c == "!")
               {
                  return; // EARLY EXIT
               }
            }
         }
         
         let remainderStart = scanner.string.index(scanner.string.startIndex, offsetBy: scanner.scanLocation)
         fRemainder = String(scanner.string[remainderStart...])
      }
   }
   
   private func AddCell(withState state: Character, count: Int = 1)
   {
      if (state == "o")
      {
         for _ in 0..<count
         {
            fCoordinates.append(fCol)
            fCoordinates.append(fRow)
            fCol += 1
         }
      }
      else
      {
         fCol += count
      }
   }
 
   var fRow: Int = 0
   var fCol: Int = 0
   var fRemainder: String = ""

   /** x,y coordinate pairs in a simple array */
   public var coordinates : [Int] { return fCoordinates }

   var fCoordinates : [Int] = []
}
