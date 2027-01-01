# GitHub Branch Handoff

Repository: https://github.com/gilestech1nc-star/Supercell-Game
New branch: `godot-complete-development`

This environment has no authenticated GitHub access, so nothing was pushed and `main` was not touched. To publish this Godot edition without destroying history:

```bash
git clone https://github.com/gilestech1nc-star/Supercell-Game.git
cd Supercell-Game
git checkout main
git pull
git checkout -b godot-complete-development
mkdir -p godot
# copy the contents of SUPERCELL_Godot into godot/  (keeps Unity main intact)
cp -R /path/to/SUPERCELL_Godot/. godot/
git add godot
git commit -m "Add complete Godot edition: 5-chapter Calder campaign"
git push -u origin godot-complete-development
```

Recommended layout: Godot project under `godot/` on that branch so the Unity work on `main` remains preserved and comparable. Open a pull request from `godot-complete-development` only after Godot import, playtest and Android export evidence exist. Never force-push.
