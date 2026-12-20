import json, os, sys, urllib.request, urllib.error, time
L=json.load(open('lines.json',encoding='utf-8'))
key=os.environ['ELEVENLABS_API_KEY']
voice=sys.argv[1]; only=sys.argv[2:] 
settings={"stability":0.45,"similarity_boost":0.78,"style":0.35,"use_speaker_boost":True}
log=[]
for i,l in enumerate(L):
    if only and l['file'] not in only: continue
    body={"text":l['text'],"model_id":"eleven_multilingual_v2","voice_settings":settings}
    if i>0: body["previous_text"]=L[i-1]['text']
    if i<len(L)-1: body["next_text"]=L[i+1]['text']
    req=urllib.request.Request(f"https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format=mp3_44100_128", data=json.dumps(body).encode(), headers={"xi-api-key":key,"Content-Type":"application/json","Accept":"audio/mpeg"}, method="POST")
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                data=r.read(); cost=r.headers.get('character-cost')
            open(f"raw/{l['file']}.mp3",'wb').write(data)
            print(l['file'], len(data), 'bytes', 'cost', cost, flush=True); break
        except urllib.error.HTTPError as e:
            print('HTTP', e.code, l['file'], e.read()[:300], flush=True)
            if e.code in (401,402,422): sys.exit(1)
            time.sleep(3)
        except Exception as e:
            print('ERR', l['file'], e, flush=True); time.sleep(3)
