"""How long does a stranger wait for a first answer in popular open-source projects?
Sample, fixed before looking: the most starred GitHub repos pushed since 1 December 2026, in star order, until 100 of them have
at least 10 issues opened by outsiders in November 2026. Up to 50 issues a repo, oldest first in the search's own order.
Outsider: not owner, member, collaborator, nor a bot. Answer: first comment by an owner, member or collaborator who is not a bot.
GitHub shows a member who hides the membership as CONTRIBUTOR, so contributorHours (first word of anybody who has code in the repo)
is the generous count and answerHours the strict one. A closing without a word is counted apart. Read once, logins are not kept."""
import json,subprocess,sys,time
from datetime import datetime
TEAM={"OWNER","MEMBER","COLLABORATOR"}
def gql(text,**v):
    for i in range(5):
        a=["gh","api","graphql","-f","query="+text]+[x for k,w in v.items() if w is not None for x in("-f",f"{k}={w}")]
        r=subprocess.run(a,capture_output=True,text=True)
        try:
            d=json.loads(r.stdout)
            if d.get("data") and not d.get("errors"): return d["data"]
        except Exception: pass
        time.sleep(5*(i+1))
    raise SystemExit("failed: "+r.stderr[:200]+r.stdout[:200])
REPOS='query($q:String!,$c:String){search(query:$q,type:REPOSITORY,first:50,after:$c){pageInfo{endCursor hasNextPage}nodes{... on Repository{nameWithOwner stargazerCount hasIssuesEnabled}}}}'
ISS='query($q:String!){search(query:$q,type:ISSUE,first:50){issueCount nodes{... on Issue{number createdAt closedAt authorAssociation author{__typename login} timelineItems(first:1,itemTypes:[CLOSED_EVENT]){nodes{... on ClosedEvent{createdAt actor{login __typename}}}} comments(first:40){totalCount nodes{createdAt authorAssociation author{__typename login}}}}}}}'
bot=lambda a: (not a) or a["__typename"]=="Bot" or a["login"].lower().endswith(("bot","-ci","-triage")) or a["login"].lower() in("github-actions",)
T=lambda s: datetime.fromisoformat(s.replace("Z","+00:00"))
cur=None;out=[];kept=0;seen=0
while kept<100:
    d=gql(REPOS,q="stars:>15000 pushed:>2026-12-01 archived:false sort:stars-desc",c=cur)["search"]
    for r in d["nodes"]:
        if kept>=100: break
        seen+=1
        if not r["hasIssuesEnabled"]: continue
        s=gql(ISS,q=f"repo:{r['nameWithOwner']} is:issue created:2026-11-01..2026-11-30 sort:created-asc")["search"]
        rows=[]
        for n in s["nodes"]:
            if n["authorAssociation"] in TEAM or bot(n["author"]): continue
            who=n["author"]["login"]
            team=[c for c in n["comments"]["nodes"] if c["authorAssociation"] in TEAM and not bot(c["author"]) and c["author"]["login"]!=who]
            anyb=[c for c in n["comments"]["nodes"] if bot(c["author"])]
            hum=[c for c in n["comments"]["nodes"] if not bot(c["author"]) and c["author"]["login"]!=who]
            con=[c for c in hum if c["authorAssociation"] in TEAM|{"CONTRIBUTOR"}]
            H=lambda l:(T(l[0]["createdAt"])-T(n["createdAt"])).total_seconds()/3600 if l else None
            cl=(n["timelineItems"]["nodes"] or [{}])[0]; ca=cl.get("actor")
            h=(T(team[0]["createdAt"])-T(n["createdAt"])).total_seconds()/3600 if team else None
            rows.append({"n":n["number"],"answerHours":h,"contributorHours":H(con),"humanHours":H(hum),"closedBy":None if not n["closedAt"] else "unknown" if not ca else "author" if ca["login"]==who else "bot" if bot(ca) else "person","closed":bool(n["closedAt"]),"bot":bool(anyb),"comments":n["comments"]["totalCount"],"day":T(n["createdAt"]).weekday()})
        if len(rows)>=10: kept+=1; out.append({"repo":r["nameWithOwner"],"stars":r["stargazerCount"],"november":s["issueCount"],"issues":rows})
    json.dump({"read":datetime.now().isoformat()[:16],"reposSeen":seen,"repos":out},open("answers.json","w"))
    print(seen,kept,flush=True)
    if not d["pageInfo"]["hasNextPage"]: break
    cur=d["pageInfo"]["endCursor"]
