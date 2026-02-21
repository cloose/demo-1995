# Coordinate System Documentation

## Overview
This demo uses a **LEFT-HANDED coordinate system**, which was the standard for PC graphics programming in 1995 (DOS/Windows, later DirectX). Both scenes in the demo (letters and cube) use the same left-handed coordinate system, but with different camera setups.

## Coordinate System Basics

### Axes Orientation (Left-Handed)
- **X-axis**: Points to the RIGHT
- **Y-axis**: Points UP
- **Z-axis**: Points INTO the screen (away from viewer)

```
      Y (up)
      |
      |    Z (into screen, away from viewer)
      |   /
      |  /
      | /
      |/__________ X (right)
```

**Left-Hand Rule:**
- Hold up your left hand
- Point your **left thumb** to the RIGHT (+X direction)
- Point your **left index finger** UP (+Y direction)
- Extend your **left middle finger** - it points AWAY from you (+Z direction, into the screen)

All three fingers should be perpendicular to each other. You'll be looking at the back of your hand. This confirms a left-handed coordinate system.

---

## Scene 1: Letter Animation + Starfield

This is the opening sequence where letters "L", "O", "O", "S", "E" fly toward the viewer with a moving starfield background.

### Camera Setup

**Position**: 
- **Animated (`Whizz`)**: Moves from Z ≈ 512 to Z ≈ 40 as `Zoff` changes from -512 to -40
- **Stationary (`Whizz2`)**: Fixed at Z ≈ 100 when `Zoff = -100`

**Looking Direction**: Toward **-Z** (decreasing Z values, toward negative infinity)  
**Orientation**: Standard (X right, Y up)

**Camera Movement**:
- **Z-axis**: `Zoff` changes simulate camera moving closer to letters (Z: 512→40 in `Whizz`)
- **X-axis**: `Xoff` changes create sideways panning (±7 per frame in `Whizz`)
- **Y-axis**: `Yoff` stays constant at 100 (screen center)

This means: **Objects with larger Z values are closer to the camera** and appear bigger on screen.

### Object Positions

**Letters**:
- Defined at Z = 0 in local space
- Stay at Z ≈ 0 in world space (geometry doesn't move)
- Local coordinates: Y ranges from -1.75 to 1.75 units
- Rotation applied around origin before projection

**The "Flying" Effect**:
The letters **don't actually move** - the **camera moves**! 

- **`Whizz` procedure**: Camera animates from Z≈512 to Z≈40 (changing `Zoff` from -512 to -40)
  - Creates dramatic "flying toward viewer" effect
  - Letters also rotate continuously (deg += 5 per frame)
  - Camera pans sideways (Xoff ±7 per frame)
  
- **`Whizz2` procedure**: Camera fixed at Z≈100 (`Zoff = -100`)
  - Letters only rotate around Z-axis (0° to 90°)
  - No camera movement, pure rotation animation

**Starfield**:
- 32 stars at various screen positions
- No 3D depth (pure 2D screen coordinates)
- Move across screen with `xinc` and `yinc` to create parallax effect

### Projection: Perspective

**Formula** (from `DrawPoints` procedure):
```pascal
screen_x = (world_x × 2000) / -(world_z + Zoff) + Xoff
screen_y = Yoff - (world_y × 2000) / -(world_z + Zoff)
```

**How it works**:
- With `Zoff = -100`, divisor becomes `100 - Z`
- Larger Z → smaller divisor → larger screen coordinates
- Divides X and Y by depth to create perspective
- **Scale factor**: 2000 (chosen for appropriate letter size)

### View Frustum

**Near Clipping Plane**:
- Position: `Z = -Zoff` (e.g., Z = 100 when `Zoff = -100`)
- Objects at or beyond this Z are clipped (test: `Z + Zoff < 0`)
- Prevents division by zero

**Far Clipping Plane**:
- None (objects can extend to Z → -∞)
- They just get progressively smaller

**Visible Range**:camera far away)
  - `Zoff = -40`: objects visible when Z < 40 (camera very close)
  
**Camera Movement (not Object Movement!)**:
- The letters remain at Z ≈ 0 in world space
- `Zoff` changing from -512 to -40 is equivalent to:
  - Camera moving from Z ≈ 512 toward Z ≈ 40
  - Camera "flying toward" the stationary letters
- This is an optimization: cheaper to add an offset than move all vertices
- `Xoff` simultaneously changes (±7 per frame) to pan the camera sidewaysless than 100
- During animation: `Zoff` varies from -512 to -40
  - `Zoff = -512`: objects visible when Z < 512 (very far view)
  - `Zoff = -40`: objects visible when Z < 40 (close view)
  - This creates the zoom effect

**Depth Relationship**:
- Z = 99 (with Zoff=-100): divide by 1 → **very close** (huge)
- Z = 50: divide by 50 → medium distance
- Z = 0: divide by 100 → far away (this is where letters are!)
- Z = -100: divide by 200 → very far away (tiny)

**Important**: Since letters are at Z ≈ 0, when `Zoff = -100`, they appear at divisor 100 (medium size). As `Zoff` increases to -40, the effective camera moves from Z=100 to Z=40, making the stationary letters appear to "fly toward" us and grow larger.

**Field of View**:
- **Horizontal FOV**: 2 × atan(160/2000) ≈ **9.15°** (very narrow!)
- **Vertical FOV**: 2 × atan(100/2000) ≈ **5.73°**
- **Aspect Ratio**: 320:200 = 16:10
- Creates a "telephoto lens" effect - objects appear zoomed in

### Coordinate Pipeline

```
1. Local Space (Object)
   Letters defined: Y = -1.75 to 1.75, Z = 0
   
2. Rotation (RotatePoints)
   ↓ Apply rotation matrices
   → Stored in translated[] array
   
3. World Space
   Letters stay at Z ≈ 0
   ↓ Zoff is added during projection (not here!)
   
4. Camera-Relative Space (implicit)
   ↓ Add Zoff in projection formula
   → Z_camera = Z_world + Zoff
   → This simulates camera movement
   
5. Screen Space (DrawPoints)
   ↓ Perspective projection
   screen_x = (X × 2000) / -(Z + Zoff) + Xoff
   screen_y = Yoff - (Y × 2000) / -(Z + Zoff)
   
6. Display
   → VGA 320×200 pixels
```

**Key Insight**: `Zoff` is added in the projection step, not during world transformation. This means the letter geometry never moves - instead, the camera effectively moves by changing the Z-offset. Combined with `Xoff` changes, this creates diagonal "camera flyby" motion.

---

## Scene 2: Rotating Cube

This is the interactive 3D cube that can be rotated and moved with keyboard controls.

### Viewer Setup

**Position**: `vp = (0, 0, -2, 1)`  
**Looking Direction**: Toward **+Z** (into the screen, increasing Z values)  
**Orientation**: Standard (X right, Y up)

This viewer vector is used **only for backface culling** - to determine which cube faces are visible.

### Object Position

**Cube**:
- Centered at origin (0, 0, 0)
- Vertices: from (-1, -1, -1) to (1, 1, 1)
- 6 faces with precalculated normals
- Geometry loaded from `CUBE.3D` file

### Projection: Orthographic (Parallel)

**Formula** (from `draw` procedure):
```pascal
screen_x = world_x × 30 + 160
screen_y = 100 - (world_y × 30)
```

**How it works**:
- **Scale factor**: dist × ratio = 2 × 15 = **30**
- **No Z-division**: all objects same size regardless of depth
- Direct scaling: 1 world unit = 30 pixels
- **Screen center**: (160, 100)

**Characteristics**:
- Parallel projection lines (no perspective)
- No size change with distance
- Like a technical/engineering drawing
- Objects at different depths overlay without size scaling

### View Volume (Not a Frustum)

**Shape**: Rectangular prism (parallel sides, not a pyramid)

**Clipping**:
- **No Z-clipping** in the projection
- Objects are NOT clipped based on Z distance
- Visibility determined solely by backface culling

**Visible Area**:
- Width: 320 pixels ÷ 30 = **10.67 world units**
- Height: 200 pixels ÷ 30 = **6.67 world units**
- Centered at (160, 100) in screen space

**Field of View**:
- **FOV = 0°** (orthographic = infinite focal length)
- No perspective distortion

### Backface Culling

Since there's no Z-clipping, visibility is determined by which faces point toward the viewer.

**Algorithm** (`plane_eli` procedure):
1. Calculate dot product: `dot = normal.z × vp.z = normal.z × (-2)`
2. Calculate angle: `angle = acos(dot / magnitude)`
3. Test: if `angle < 90°` → face is visible

**Result**:
- Faces with `normal.z < 0` are visible (pointing toward +Z, where viewer is looking)
- Faces with `normal.z > 0` are hidden (pointing away)
- Faces with `normal.z = 0` are edge-on

**Shading**:
- Visible faces get a color based on angle (0° to 90°)
- More front-facing → lighter color
- More side-facing → darker color

### Coordinate Pipeline

```
1. Local Space (Object)
   Cube loaded from CUBE.3D: vertices at ±1
   
2. Copy (kopieretabs)
   ↓ Create working copy
   → temp_vek (vertices), temp_pl (faces)
   
3. Transformations
   ↓ Apply rotation(xdeg, ydeg, zdeg)
   ↓ Apply translation (arrow keys)
   ↓ Apply scaling (+/- keys)
   → All in world space
   
4. Visibility Test (plane_eli)
   ↓ Backface culling using viewer at Z=-2
   → Mark faces as visible/hidden
   
5. Screen Space (draw)
   ↓ Orthographic projection
   screen_x = X × 30 + 160
   screen_y = 100 - (Y × 30)
   
6. Rasterization (fillpoly)
   → Draw visible faces with shading
```

**Key Point**: All transformations (rotation, translation, scaling) happen around the object's center (`mittelpunkt`), which is initially at the origin (0, 0, 0).

### Cube Geometry (CUBE.3D)

**Vertices** (8 corners):
```
Vertex 1: (-1,  1,  1)  front-top-left
Vertex 2: (-1, -1,  1)  front-bottom-left
Vertex 3: ( 1, -1,  1)  front-bottom-right
Vertex 4: ( 1,  1,  1)  front-top-right
Vertex 5: (-1,  1, -1)  back-top-left
Vertex 6: (-1, -1, -1)  back-bottom-left
Vertex 7: ( 1, -1, -1)  back-bottom-right
Vertex 8: ( 1,  1, -1)  back-top-right
```

**Face Normals** (precomputed in file):
```
Front  (Z=+1):  ( 0,  0,  1)  points into screen (+Z)
Right  (X=+1):  ( 1,  0,  0)  points right (+X)
Back   (Z=-1):  ( 0,  0, -1)  points toward viewer (-Z)
Left   (X=-1):  (-1,  0,  0)  points left (-X)
Top    (Y=+1):  ( 0,  1,  0)  points up (+Y)
Bottom (Y=-1):  ( 0, -1,  0)  points down (-Y)
```

In the left-handed system:
- Front face (Z=+1) points "into the screen"
- Back face (Z=-1) points "toward the viewer"
- With viewer at Z=-2 looking toward +Z, the back face is front-facing!

---

## Why Two Different Camera Setups?

The demo has two distinct rendering effects that use different approaches:

**Letters** (Scene 1):
- Need **realistic perspective** for dramatic "flying through space" effect
- **Camera moves** (via `Zoff`) while letters stay stationary - optimization!
- Letters at Z=0, camera moves from Z≈512 to Z≈40
- Narrow FOV (9°) creates telephoto/zoomed feel
- `Xoff` and `Yoff` create screen-space panning (camera movement in X/Y)

**Cube** (Scene 2):
- Need **simple rotation visualization**
- Orthographic projection shows clean geometry without distortion
- **Cube rotates** while camera is stationary
- Backface culling with viewer at Z=-2 looking +Z
- Easy to understand which faces are front/back

Both use the **same left-handed coordinate system** - they just have different camera positions and projection types to achieve different visual effects.

