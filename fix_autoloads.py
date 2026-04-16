import os
import re

with open('project.godot', 'r') as f:
    lines = f.readlines()

new_lines = []
in_autoload = False

for line in lines:
    if line.startswith('[autoload]'):
        in_autoload = True
        new_lines.append(line)
        continue
    
    if in_autoload and line.startswith('['):
        in_autoload = False
    
    if in_autoload and '="*res://' in line:
        # Extract the path: e.g., res://addons/dialogue_manager/dialogue_manager.gd
        path_match = re.search(r'res://([^"]+)', line)
        if path_match:
            relative_path = path_match.group(1)
            # Check if file exists on disk
            if not os.path.exists(relative_path):
                print(f"MISSING FILE: {relative_path} - Commenting out.")
                new_lines.append(f";{line}") # Add semicolon to comment it out
                continue
    
    new_lines.append(line)

with open('project.godot', 'w') as f:
    f.writelines(new_lines)
