"""Static checks only; run with Python 3 from the project root."""
from pathlib import Path
from collections import deque
import re

ROOT = Path(__file__).resolve().parents[1]
# Every literal res:// path used by a scene/script/config should exist.
refs = 0
for p in ROOT.rglob('*'):
    if p.suffix not in ('.gd', '.tscn', '.godot', '.import'):
        continue
    for ref in re.findall(r'res://([^"\s]+)', p.read_text(encoding='utf-8')):
        if ref.startswith('.godot/'):
            continue  # Godot regenerates imports.
        assert (ROOT / ref).exists(), (p.name, ref)
        refs += 1
print(f'PASS: {refs} resource path references resolve.')

# Model the same 32px navigation grid and 19px obstacle clearance as game_scene.gd.
for name, num, expected in [('GameScene',1,3),('Level2',2,5),('Level3',3,1)]:
    text = (ROOT / f'world/{name}.tscn').read_text()
    assert f'level_number = {num}' in text
    blocks = re.split(r'(?=^\[node )',text,flags=re.M)[1:]
    rects=[(576,20,1152,40),(20,324,40,648),(1132,324,40,648),(576,628,1152,40)]
    points={}
    enemies=[]
    for block in blocks:
        n=re.search(r'name="([^"]+)"',block).group(1)
        match=re.search(r'position = Vector2\(([-\d.]+), ([-\d.]+)\)',block)
        if not match: continue
        x,y=map(float,match.groups())
        if n.startswith('StonePillar'): rects.append((x,y,58,58))
        elif n.startswith('WoodenCrate'): rects.append((x,y,48,48))
        elif n.startswith('RuinedWall'):
            rects.append((x,y,30,126) if 'rotation = 1.570' in block else (x,y,126,30))
        elif n.startswith(('Enemy','Boss','HealthPickup','Player')):
            points[n]=(x,y)
            if n.startswith(('Enemy','Boss')): enemies.append(n)
    assert len(enemies)==expected, (name,enemies)
    if num<3:
        x,y=map(float,re.search(r'exit_position = Vector2\(([-\d.]+), ([-\d.]+)\)',text).groups())
        points['Exit']=(x,y)
    def open_point(x,y,margin):
        return all(abs(x-cx)>=w/2+margin or abs(y-cy)>=h/2+margin for cx,cy,w,h in rects)
    for n,(x,y) in points.items():
        assert open_point(x,y,23 if n=='Boss' else 16), (name,n,'spawn intersects a wall')
    cells={(x,y) for x in range(36) for y in range(21) if y*32+16<648 and open_point(x*32+16,y*32+16,19)}
    def nearest(p):
        return min(cells,key=lambda c:(c[0]*32+16-p[0])**2+(c[1]*32+16-p[1])**2)
    start=nearest(points['Player']); seen={start}; queue=deque([start])
    while queue:
        x,y=queue.popleft()
        for n in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
            if n in cells and n not in seen:
                seen.add(n);queue.append(n)
    assert all(nearest(p) in seen for p in points.values()), (name,'disconnected spawn')
    print(f'PASS: Level {num}: {expected} enemies; all {len(points)} spawn/exit points clear and connected on the navigation grid.')
print('Static checks passed. This is not an engine playtest.')
