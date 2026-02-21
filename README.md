# DEMO.PAS - MS-DOS 3D Demo (1995)

This was my first attempt at creating a demo back in 1995, written in Turbo Pascal for MS-DOS (320x200 in 256 colors). 

While quite simple, it was an exciting learning experience in 3D graphics programming, VGA mode 13h, and direct hardware manipulation. The demo features 3D letter animations, a starfield, and an interactive rotating cube.

## Historical Context

This demo incorporates some demoscene programming techniques from the mid-1990s era:
- Direct VGA memory manipulation (`$A000` segment)
- Custom 3D math routines (no hardware acceleration)
- Double buffering using virtual screens
- Assembly language for performance-critical operations
- Pre-calculated sine/cosine lookup tables for fast trigonometry

## Demo Elements

![Demo Screenshot 1](media/demo_001.png)
![Demo Screenshot 2](media/demo_002.png)
![Demo Screenshot 3](media/demo_003.png)
![Demo Screenshot 4](media/demo_004.png)

### 1. 3D Letter Animation
- Flying 3D letters
- Letters rotate and zoom through 3D space

### 2. Starfield Background
- Parallax scrolling starfield
- 32 stars in 3 different layers (depths)
- Creates motion effect during letter animation

### 3. 3D Rotating Cube
- Real-time wireframe/filled polygon cube
- Loaded from external 3D object file (`CUBE.3D`) with custom parser
- Interactive rotation on X, Y, and Z axes
- Flat shading with normal vector calculations
- Translation and scaling support

## Technical Details

- **Platform:** MS-DOS 16-bit real mode
- **Graphics Mode:** Mode 13h (320x200, 256 colors)
- **Language:** Turbo Pascal 7.0
- **Architecture:** 8086/80186 compatible
- **Memory Model:** Large

## System Requirements

### Build System (Linux)
- Free Pascal Compiler 3.2.2+ with i8086 cross-compiler
- GNU Make

### Runtime (DOSBox)
- DOSBox 0.74+
- Any modern Linux distribution

### Original Target (1995)
- IBM PC 80186 or better
- VGA graphics adapter
- MS-DOS 3.0+
- ~64KB free memory

## Building on Linux

### Prerequisites

1. **Free Pascal Cross Compiler for MS-DOS**
   ```bash
   # Download from: https://www.freepascal.org/down/i8086/msdos.var
   # Or install via package manager (if available)
   sudo apt-get install fp-compiler-3.2.2
   ```

2. **DOSBox**
   ```bash
   sudo apt-get install dosbox
   ```

### Build Instructions

```bash
# Build the demo
make all

# Or build individual components
make DEMO
```

The compiler creates `DEMO.exe`, a 16-bit MS-DOS executable.

## Running the Demo

### Quick Start

```bash
# Run with optimized DOSBox configuration
make run
```

### Manual Execution

```bash
# Run with custom DOSBox config
dosbox -conf dosbox.conf DEMO.exe

# Or run in default DOSBox
dosbox DEMO.exe
```

### DOSBox Configuration

The included `dosbox.conf` provides optimal settings:
- **Window Size:** 1280x800 (4x scaling)
- **CPU Cycles:** 5000 (mid-90s PC speed)
- **Keyboard Layout:** German (QWERTZ)
- **Scaler:** normal4x for crisp pixel art

## Controls

### 3D Cube Interactive Mode

**Regular Keys:**
- `x` - Increase X-axis rotation speed
- `y` - Increase Y-axis rotation speed
- `z` - Increase Z-axis rotation speed
- `+` - Scale up (zoom in)
- `-` - Scale down (zoom out)

**Extended Keys (German QWERTZ layout):**
- `X` - Decrease X-axis rotation speed
- `Y` - Decrease Y-axis rotation speed
- `Z` - Decrease Z-axis rotation speed
- `←` - Translate left
- `→` - Translate right
- `↑` - Translate up
- `↓` - Translate down

**Exit:**
- `ESC` - Quit demo

> **Note:** The demo uses German keyboard layout. Keys Y and Z are swapped compared to US QWERTY keyboards.

## Project Structure

```
.
├── DEMO.PAS        # Main program
├── GLOBAL.PAS      # Global constants and letter definitions
├── MATHE.PAS       # Math functions (sin, cos, arccos)
├── MATRIX.PAS      # Matrix operations
├── VEKTOR.PAS      # Vector operations
├── CUBE.3D         # 3D cube object file
├── Makefile        # Build configuration
├── dosbox.conf     # DOSBox configuration
└── README.md       # This file
```

## License

Original code © 1995 Christian Loose

## Additional Notes

- The program performs backface culling for hidden surface removal
- Flat shading is calculated using normal vectors and viewing angle
- All 3D calculations use homogeneous coordinates (4D vectors)
- Sine and cosine values are pre-calculated at startup and stored in lookup tables (-360° to 360°) to avoid expensive trigonometric calculations during rotation
- The palette is programmatically initialized with red gradient (63-1) for cube shading
