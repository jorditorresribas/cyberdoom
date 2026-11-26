"""Reparto de energía: sintes (armónico >250 Hz), bajo (armónico <250 Hz), batería (percusivo)."""
import wave, sys, numpy as np
from numpy.lib.stride_tricks import sliding_window_view as swv
def an(f):
    w=wave.open(f); x=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(np.float32)/32768; sr=w.getframerate()
    n,h,k=2048,512,17; fr=swv(x,n)[::h]*np.hanning(n); S=np.abs(np.fft.rfft(fr,axis=1)).T; p=k//2
    H=np.median(swv(np.pad(S,((0,0),(p,p)),mode='edge'),k,axis=1),axis=-1)
    P=np.median(swv(np.pad(S,((p,p),(0,0)),mode='edge'),k,axis=0),axis=-1)
    mh=H**2/(H**2+P**2+1e-12); E=S**2; T=E.sum(); hi=np.fft.rfftfreq(n,1/sr)>=250
    return (E*mh)[hi].sum()/T*100, (E*mh)[~hi].sum()/T*100, (E*(1-mh)).sum()/T*100, len(x)/sr
print(f"{'tema':22s} sintes  bajo  bateria  dur")
for f in sys.argv[1:]:
    s,b,d,t=an(f); print(f"{f.split('/')[-1][:-4]:22s} {s:5.1f}% {b:5.1f}% {d:5.1f}%  {t:4.0f}s")
