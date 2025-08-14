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
    
    private var liveCellCache: [CGRect] = []
    private let liveColor: CGColor
    private let transparentLiveColor: CGColor
    
    init(liveColor: CGColor) {
        self.liveColor = liveColor
        self.transparentLiveColor = liveColor.copy(alpha: 0.6) ?? liveColor
    }
    
    func draw(
        layer: CALayer,
        context: CGContext,
        world: World,
        cellBounds: [CGRect],
        inLiveResize: Bool
    ) {
        guard !cellBounds.isEmpty else { return }
        
        handleLiveResize(layer: layer, inLiveResize: inLiveResize)
        
        buildLiveCellRects(world: world, cellBounds: cellBounds)
        
        drawLiveCells(context: context)
        
        drawGridLines(context: context, cellBounds: cellBounds)
    }
    
    private func handleLiveResize(layer: CALayer, inLiveResize: Bool) {
        guard inLiveResize else { return }
        
        let frame = layer.frame
        layer.setValue(
            CIVector(x: frame.size.width / 2.0, y: frame.size.height / 2.0),
            forKeyPath: "filters.zoomBlur.inputCenter"
        )
    }
    
    private func buildLiveCellRects(world: World, cellBounds: [CGRect]) {
        liveCellCache.removeAll(keepingCapacity: true)
        
        for index in world.fGrid.indices {
            if world.fGrid[index] == 1.0 && index < cellBounds.count {
                let bounds = insetCellBounds(cellBounds[index])
                liveCellCache.append(bounds)
            }
        }
    }
    
    private func insetCellBounds(_ bounds: CGRect) -> CGRect {
        if bounds.width > 2.0 && bounds.height > 2.0 {
            return bounds.insetBy(dx: 1.0, dy: 1.0)
        }
        return bounds
    }
    
    private func drawLiveCells(context: CGContext) {
        context.setFillColor(transparentLiveColor)
        context.fill(liveCellCache)
    }
    
    private func drawGridLines(context: CGContext, cellBounds: [CGRect]) {
        guard !cellBounds.isEmpty else { return }
        
        let cellSize = cellBounds[0].size
        guard cellSize.width > 8 && cellSize.height > 8 else { return }
        
        context.setStrokeColor(NSColor.gray.cgColor)
        for bounds in cellBounds {
            context.stroke(bounds)
        }
    }
}