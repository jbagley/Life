//
//  LifeRenderer.swift
//  Life
//
//  Created by Jason Bagley on 8/14/25.
//  Copyright © 2025 Jason Bagley. All rights reserved.
//

import Cocoa
import QuartzCore

final class LifeRenderer {
    
    func draw(
        layer: CALayer,
        context: CGContext,
        liveCellRects: [CGRect],
        frameSize: CGSize,
        gridRows: Int,
        gridCols: Int,
        liveColor: CGColor,
        inLiveResize: Bool
    ) {
        handleLiveResize(layer: layer, inLiveResize: inLiveResize)
        
        drawLiveCells(context: context, liveCellRects: liveCellRects, liveColor: liveColor)
        
        drawGridLines(context: context, frameSize: frameSize, gridRows: gridRows, gridCols: gridCols)
    }
    
    private func handleLiveResize(layer: CALayer, inLiveResize: Bool) {
        guard inLiveResize else { return }
        
        let frame = layer.frame
        layer.setValue(
            CIVector(x: frame.size.width / 2.0, y: frame.size.height / 2.0),
            forKeyPath: "filters.zoomBlur.inputCenter"
        )
    }
    
    private func drawLiveCells(context: CGContext, liveCellRects: [CGRect], liveColor: CGColor) {
        let transparentColor = liveColor.copy(alpha: 0.6) ?? liveColor
        context.setFillColor(transparentColor)
        context.fill(liveCellRects)
    }
    
    private func drawGridLines(context: CGContext, frameSize: CGSize, gridRows: Int, gridCols: Int) {
        let cellWidth = frameSize.width / CGFloat(gridCols)
        let cellHeight = frameSize.height / CGFloat(gridRows)
        
        guard cellWidth > 8 && cellHeight > 8 else { return }
        
        context.setStrokeColor(NSColor.gray.cgColor)
        
        // Vertical lines
        (0...gridCols).forEach { col in
            let x = CGFloat(col) * cellWidth
            context.move(to: CGPoint(x: x, y: 0))
            context.addLine(to: CGPoint(x: x, y: frameSize.height))
        }
        
        // Horizontal lines  
        (0...gridRows).forEach { row in
            let y = CGFloat(row) * cellHeight
            context.move(to: CGPoint(x: 0, y: y))
            context.addLine(to: CGPoint(x: frameSize.width, y: y))
        }
        
        context.strokePath()
    }
}