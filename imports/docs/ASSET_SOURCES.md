# Ezra's Quest - Free Asset Sources

## Character Models (Player & NPCs)

### Kenney Assets (CC0 - Public Domain)
- **Animated Characters 2**: https://kenney.nl/assets/animated-characters-2
  - Includes: Adventurer, Mage, Skeleton, Zombie
  - Format: GLTF/GLB with animations
  - Use for: Player base, generic NPCs

### KayKit (CC0 - Public Domain)
- **Adventurers**: https://kaylousberg.itch.io/kaykit-adventurers
  - Includes: Knight, Mage, Rogue, Barbarian (16+ characters)
  - Format: FBX/GLTF
  - Use for: Player, quest NPCs

- **Dungeon Pack**: https://kaylousberg.itch.io/kaykit-dungeon
  - Includes: Skeletons, Goblins, Slime
  - Use for: Enemies

### Quaternius (CC0 - Public Domain)
- **Ultimate Animated Characters**: https://quaternius.com/packs/ultimateanimatedcharacters.html
  - 36+ animated characters
  - Use for: NPCs across all 20 categories

## Mount Models

### Dragons & Creatures
- **Quaternius Dragons**: https://quaternius.com/packs/animateddragons.html
  - Multiple dragon types
  - Use for: Dragon mount

- **KayKit Skies**: https://kaylousberg.itch.io/kaykit-skies
  - Flying creatures, birds
  - Use for: Griffin, Pegasus concepts

### Custom Mounts Needed
- Phoenix (fire bird) - Can recolor dragon or create from bird base

## Environment Assets

### Nature & Terrain
- **Kenney Nature Kit**: https://kenney.nl/assets/nature-kit
  - Trees, rocks, grass, flowers
  - Low-poly style

- **Quaternius Nature Pack**: https://quaternius.com/packs/ultimatenaturepack.html
  - 100+ nature props
  - Perfect for hub world

### Buildings
- **Kenney Medieval Buildings**: https://kenney.nl/assets/medieval-building-kit
- **KayKit Medieval Builder**: https://kaylousberg.itch.io/kaykit-medieval-builder

## UI Assets

### Icons
- **Kenney Game Icons**: https://kenney.nl/assets/game-icons
  - 200+ icons for inventory, abilities, quests

- **Game-Icons.net**: https://game-icons.net/
  - Thousands of SVG icons (CC BY 3.0)

## Audio

### Sound Effects
- **Kenney Interface Sounds**: https://kenney.nl/assets/interface-sounds
- **Kenney RPG Audio**: https://kenney.nl/assets/rpg-audio

### Music
- **Incompetech**: https://incompetech.com/music/
  - Kevin MacLeod's royalty-free music
  - Perfect for: Hub world, quests, battles

## Animations (Mixamo)

### Free Mixamo Animations (Requires Adobe Account)
Website: https://www.mixamo.com/

**Needed Animations:**
- Idle, Walk, Run, Sprint
- Jump, Double Jump, Land
- Roll (dodge)
- Attack (sword swing)
- Spin Attack
- Swimming (swim idle, swim forward)
- Climbing
- Flying/Gliding
- Victory/Celebration
- Emotes (wave, dance, cheer)


## Installation Script

Run this on a desktop with proper network:

```bash
#!/bin/bash
ASSETS_DIR="./assets"

# Kenney Characters
curl -L -o "$ASSETS_DIR/kenney_characters.zip" \
  "https://kenney.nl/media/pages/assets/animated-characters-2/7b2c36fc40-1696269545/kenney_animated-characters-2.zip"

# Kenney Nature
curl -L -o "$ASSETS_DIR/kenney_nature.zip" \
  "https://kenney.nl/media/pages/assets/nature-kit/b45c9f68f5-1677583674/kenney_nature-kit.zip"

# Kenney UI
curl -L -o "$ASSETS_DIR/kenney_icons.zip" \
  "https://kenney.nl/media/pages/assets/game-icons/7d1e90b89b-1677583663/kenney_game-icons.zip"

# Extract all
for zip in "$ASSETS_DIR"/*.zip; do
  unzip -o "$zip" -d "$ASSETS_DIR"
done
```

## Asset Organization

After downloading, organize into:
```
assets/
├── models/
│   ├── characters/     # Player, human NPCs
│   ├── creatures/      # Mounts, enemies, pets
│   ├── environment/    # Trees, rocks, props
│   └── buildings/      # Quest buildings, houses
├── textures/
│   ├── terrain/        # Ground textures
│   ├── ui/             # Icons, buttons
│   └── effects/        # Particles, auras
├── audio/
│   ├── sfx/            # Sound effects
│   └── music/          # Background music
└── animations/         # Mixamo animations
```

## License Summary

| Source | License | Attribution Required |
|--------|---------|---------------------|
| Kenney | CC0 | No |
| KayKit | CC0 | No |
| Quaternius | CC0 | No |
| Mixamo | Free for personal/commercial | Check terms |
| Incompetech | CC BY 3.0 | Yes (credit Kevin MacLeod) |
| Game-Icons.net | CC BY 3.0 | Yes |
