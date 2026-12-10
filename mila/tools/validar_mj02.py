#!/usr/bin/env python3
"""Checks shipped MJ02 JSON and local assets; no dependencies."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
DIR=ROOT/'assets/mila/minijuegos/mj02'
assert DIR.exists(),'Missing MJ02 folder'
manifest=json.loads((DIR/'manifest_mj02.json').read_text(encoding='utf-8'))
assert len(manifest['missions'])==3
for mission in manifest['missions']:
 f=ROOT/mission['data_asset']; assert f.is_file(),f
 data=json.loads(f.read_text(encoding='utf-8'))
 assert data['mission_id']==mission['mission_id']
 assert not data['audio_enabled'] and not data['speech_recognition_enabled']
 assert data['progress_total']==len(data['steps'])==3
 assert (ROOT/data['background_asset']).is_file()
 seen=set()
 for step in data['steps']:
  assert step['step_id'] not in seen; seen.add(step['step_id'])
  assert step['teach']['awajun_text'].strip() and step['teach']['spanish_text'].strip()
  ch=step['challenge'];choices=ch['choices'];assert len(choices)==3
  ids=[c['id'] for c in choices]
  assert len(ids)==len(set(ids)),f'duplicate choices {step["step_id"]}'
  assert ch['correct_choice_id'] in ids
  for c in choices:
   assert (c['awajun_text'] if ch['choice_kind']=='awajun' else c['spanish_text']),f'empty choice {c}'
 print(f'OK {data["mission_id"]}: {len(data["steps"])} retos')
for path in manifest['poses'].values():assert (ROOT/path).is_file(),path
print('Validación completada: 3 misiones, 9 retos, recursos presentes.')
