# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build and Development Commands

### Building and Running
- **Build**: Use Xcode (open Life.xcodeproj) or `xcodebuild -project Life.xcodeproj -scheme Life build`
- **Run**: Use Xcode's Run button or `open build/Release/Life.app` after building
- **Clean**: `xcodebuild -project Life.xcodeproj -scheme Life clean`

### Testing
- **Run all tests**: `xcodebuild -project Life.xcodeproj -scheme Life test`
- **Run specific test**: Use Xcode's Test Navigator or add `-only-testing:LifeTests/WorldTests/testName`
- Test files located in `LifeTests/` and `LifeUITests/`

### Code Quality
- **Swift version**: 5.10 (set in project settings)
- **Deployment target**: macOS 10.13
- No external linters configured - use Xcode's built-in analysis

## Architecture Overview

### Core Components Hierarchy
The application follows a layered architecture for the Game of Life simulation:

1. **Matrix Layer** (`Matrix.swift`): Base class providing 2D Float array operations with subscript access
2. **World Layer** (`World.swift`): Extends Matrix, represents the game grid with cell states
3. **Game Logic** (`GameOfLife.swift`): Implements Conway's Game of Life rules, manages simulation state, and handles performance-critical neighbor counting using SIMD operations via Accelerate framework
4. **Rendering Pipeline**: 
   - `LifeView.swift`: Custom NSView managing CALayer
   - `LifeRenderer.swift`: Dedicated rendering logic using Core Graphics
   - Uses double buffering with two World instances for efficient state transitions

### File Format Handling
The app uses a strategy pattern for parsing different Game of Life file formats:
- `LifeFile.swift`: Handles Life 1.06 format (.lif files)
- `RleFile.swift`: Handles Run Length Encoded format (.rle files)
- `SpeciesManager.swift`: Manages 14 predefined patterns stored in `Species/` directory

### Performance Architecture
- **SIMD Optimization**: Uses Accelerate framework's vDSP functions for vectorized neighbor counting (5x faster than naive approach)
- **Convolution-based neighbor counting**: Efficient matrix operations for rule application
- **CALayer rendering**: Hardware-accelerated drawing with optional Core Image filters
- **Wrapping boundaries**: Implemented via padding for seamless edge transitions

### Key Patterns and Conventions
- **MVC Architecture**: Clear separation between LifeViewController, LifeView, and GameOfLife model
- **Property Observers**: Used for UI updates when game state changes
- **Error Handling**: Proper Swift error handling for file I/O operations
- **Modern Swift**: Uses Swift 5.10 features, optionals, and safety patterns throughout