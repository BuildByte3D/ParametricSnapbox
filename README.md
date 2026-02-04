# Parametric Snapbox with Cover and Customizable Cells

A fully customizable 3D-printable storage box with snap-on lid and configurable compartments.

## Key Features

- Fully customizable dimensions (internal or external sizing)
- Adjustable grid layout with rows and columns
- Advanced cell spanning for larger compartments
- Snap-on lid with adjustable tolerance
- Custom SVG lid engraving support
- Color customization for all components
- Optional lid watermark showing internal dividers
- Pre-configured grid presets

## Setup & Dependencies

This project requires **BOSL2** (Belfry OpenSCAD Library 2).

```bash
# Clone this repository with BOSL2 submodule
git clone --recursive https://github.com/BuildByte3D/ParametricSnapbox.git

# Or if already cloned, initialize the submodule
git submodule update --init --recursive
```

BOSL2 repository: https://github.com/BelfrySCAD/BOSL2

## Usage

1. Open `BoxEngraving.scad` in **OpenSCAD**
2. Enable **Customizer**: View → Customizer (or `Ctrl+Shift+P`)
3. Adjust parameters in the customizer panel
4. Preview changes, then render and export as STL

Alternative: customize and download from MakerWorld:
https://makerworld.com/en/models/476274-parametric-box-with-cover-and-customizable-cells

## Print Settings

Recommended settings (adjust for your printer):
- Layer Height: 0.2mm
- Infill: 15%
- Walls: 2
- Support: Usually not needed

**Tip**: Adjust **Lid Tolerance** parameter if using non-standard flow rates.

## Recent Updates

- **2025-07-27**: Fixed single-column bug, removed duplicate lid wall, added "Box Height is Total" option
- **2024-09-25**: Custom color support for all components
- **2024-09-05**: Image rotation for lid engraving
- **2024-08-07**: Custom SVG image upload
- **2024-08-05**: Box without lid option, preset configurations
- **2024-06-17**: Advanced cell spanning system

## Tips

- **Lid Fit**: Adjust tolerance (default 0.275mm) for tighter/looser fit
- **Spans**: Format is `x_cell,y_cell,x_span,y_span` separated by `-` (e.g., `1,1,2,1 - 3,1,2,1`)
- **Engraving**: Upload SVG files, use scale/offset parameters to position correctly

## License

This project is licensed under Creative Commons Attribution-NonCommercial-ShareAlike 4.0.

You may share and adapt this project for non-commercial purposes with attribution.
Commercial use, including selling physical prints, is not allowed under this license.

A separate commercial license is available.

### Commercial License

Active subscribers to the Seller tier on Patreon are granted permission to use,
print, and sell physical objects generated from this project for the duration
of their subscription.

Patreon: https://patreon.com/BuildByte3d

## Creator

**BuildByte3D**
- [MakerWorld](https://makerworld.com/en/models/476274-parametric-box-with-cover-and-customizable-cells)
- Instagram: [@buildbyte3d](https://www.instagram.com/buildbyte3d/)
- Bluesky: [@buildbyte3d.bsky.social](https://bsky.app/profile/buildbyte3d.bsky.social)
- Mastodon: [@BuildByte3d](https://mastodon.social/deck/@BuildByte3D)
- [Patreon](https://patreon.com/BuildByte3d)

---

**Enjoy organizing! 🎉**
