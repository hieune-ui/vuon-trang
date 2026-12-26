"""Generate original non-musical noise and impact effects."""
import wave, random, math, array
random.seed(17)
rate=22050
for name,seconds,cut in [('step',.17,.32),('earth',.21,.12),('scrape',.4,.55),('gate',.68,.22),('breath',1,.14),('wind',6,.025),('machine',6,.05),('leaves',6,.33),('bird',.5,.3)]:
    data=array.array('h')
    low=0
    for i in range(int(seconds*rate)):
        t=i/rate
        u=t/seconds
        low+=cut*(random.uniform(-1,1)-low)
        v=low
        if name in ('step','earth','gate'):
            v=(v+.42*math.sin(6.283*(110-42*u)*t))*math.exp(-6*u)
        elif name=='bird':
            v=.13*math.sin(6.283*(1900+480*math.sin(u*4))*t)*math.sin(math.pi*u)**3
        elif name=='machine':
            v+=.09*math.sin(math.tau*51*t)*(1+.4*math.cos(math.pi*t))
        else:
            v*=.64+.35*math.sin(math.tau*3*u)
            if name=='breath': v*=math.sin(math.pi*u)
        data.append(int(23000*v*min(1,u*100,(1-u)*100)))
    with wave.open('assets/audio/'+name+'.wav','wb') as f:
        f.setparams((1,2,rate,0,'NONE',''))
        f.writeframes(data.tobytes())
