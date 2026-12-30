#!/usr/bin/env python3
import json,sys,re,math,os
STOP=set("the a an is are to of in on for how do does where what when why which with and or you your we they this that it at be as from can i how's into using use show shows demonstrate explain explained covered discuss discussed lecture video find them doing done get got make made".split())
SYN={"gcp":["google","cloud","gcp"],"google cloud":["gcp"],"cloud":["gcp","cloud"],
"aws":["amazon","aws"],"amazon web services":["aws"],"js":["javascript"],"javascript":["js"],
"ml":["machine","learning"],"llm":["language","model","llm","llms"],"llms":["llm"],
"db":["database","sql"],"vm":["virtual","machine"],"ci":["cd","pipeline","actions"],
"notebook":["colab","jupyter"],"viz":["visualization","visualisation","chart"],"scrape":["scraping","scraper"],
"deploy":["deploy","deployment","host","hosting"],"api":["api","endpoint","rest"]}
def toks(s):
    return [w for w in re.findall(r"[a-z0-9]+",s.lower()) if w not in STOP and len(w)>1]
def expand(qt):
    s=set(qt)
    j=" ".join(qt)
    for k,vs in SYN.items():
        if k in j or k in s:
            s.update(vs)
    for w in list(s):
        if w in SYN: s.update(SYN[w])
    return s
def main():
    here=os.path.dirname(os.path.abspath(__file__))
    idx=json.load(open(os.path.join(here,"index.json")))
    q=" ".join(sys.argv[1:]); qt=toks(q); qset=expand(qt)
    df={}; docs={}
    for vid,v in idx.items():
        head=toks(" ".join(v["t"])+" "+" ".join(v["s"]))
        body=toks(" ".join(c[1] for c in v["c"]))
        docs[vid]=(set(head),head,body,v)
        for w in set(head)|set(body): df[w]=df.get(w,0)+1
    N=len(idx)
    def idf(w): return math.log(1+N/(1+df.get(w,0)))
    scored=[]
    for vid,(hset,head,body,v) in docs.items():
        s=0.0
        for w in qset:
            if w in hset: s+=6.0*idf(w)
            s+=1.2*idf(w)*math.log(1+head.count(w))
            s+=0.8*idf(w)*math.log(1+body.count(w))
        joined=" ".join(head)+" "+" ".join(body)
        for i in range(len(qt)-1):
            if qt[i]+" "+qt[i+1] in joined: s+=4.0
        if s>0: scored.append((s,vid,v))
    scored.sort(reverse=True,key=lambda x:x[0])
    links=[]
    for s,vid,v in scored[:5]:
        best_t=0; best=-1
        for t,txt in v["c"]:
            h=sum(txt.lower().count(w) for w in qset)
            if h>best: best=h; best_t=t
        links.append(f"https://www.youtube.com/watch?v={vid}&t={int(best_t)}s")
    print(json.dumps({"question":q,"links":links}))
if __name__=="__main__": main()
