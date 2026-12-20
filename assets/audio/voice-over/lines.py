import re, json
src='/workspace/yak-natum-sfx-src/scripts/story.gd'
s=open(src,encoding='utf-8').read()
def block(name):
    m=re.search(r'const '+name+r'=\[(.*?)\]\n', s, re.S)
    return m.group(1)
def strs(t): return [x for x in re.findall(r'"((?:[^"\\]|\\.)*)"', t)]
INTRO=strs(block('INTRO'))
AFTER=strs(block('AFTER'))
bouts=[]
for line in block('BOUTS').strip().splitlines():
    line=line.strip().rstrip(',')
    if not line: continue
    parts=strs(line)
    bouts.append(parts)  # name, weapon, text
ACTS=strs(block('ACTS'))
h=open('/workspace/yak-natum-sfx-src/scripts/ui/dojo_home.gd',encoding='utf-8').read()
eclipse_suffix=re.search(r'"( In the reflection.*?)"', h).group(1)
pure_suffix=re.search(r'"( My shadow falls.*?)"', h).group(1)
def slug(x): return re.sub(r'[^a-z0-9]+','_',x.lower().replace('\u2019','').replace('’','')).strip('_')
L=[]
for i,t in enumerate(INTRO):
    L.append(dict(file=f'{i:02d}_prologue_{i+1}', key=f'story.gd INTRO[{i}]', where=f'dojo_home.gd chapter(): prologue page {i+1} of 4 (story.page=={i})', text=t))
for i,(name,w,t) in enumerate(bouts):
    L.append(dict(file=f'{i+4:02d}_encounter_{i+1:02d}_{slug(name)}', key=f'story.gd BOUTS[{i}][3] ("{name}")', where=f'dojo_home.gd chapter(): encounter screen, story.step=={i}', text=t))
for i in range(4):
    L.append(dict(file=f'{18+i:02d}_after_act_{i+1}_{slug(ACTS[i])}', key=f'story.gd AFTER[{i}]', where=f'results_screen.gd story_win(): boss of act {i+1} sealed ("Mask sealed")', text=AFTER[i]))
L.append(dict(file='22_victory_non_boss', key='results_screen.gd literal', where='results_screen.gd story_win(): non-boss encounter won', text='The deal is broken. Another islander wakes from the nightmare.'))
L.append(dict(file='ending_pure_dawn', key='story.gd AFTER[4] + dojo_home.gd Pure Dawn suffix', where='dojo_home.gd chapter(): story.complete() and not story.dealt', text=AFTER[4]+pure_suffix))
L.append(dict(file='ending_eclipse_dawn', key='story.gd AFTER[4] + dojo_home.gd Eclipse Dawn suffix', where='dojo_home.gd chapter(): story.complete() and story.dealt', text=AFTER[4]+eclipse_suffix))
json.dump(L, open('lines.json','w',encoding='utf-8'), ensure_ascii=False, indent=1)
