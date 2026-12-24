"""Prints the numbers of README.md. Run measure.py first, or it reads the published rows (projects numbered, not named)."""
import os
import json,statistics as st,collections
d=json.load(open("answers.json" if os.path.exists("answers.json") else "rows.json"));R=d["repos"];I=[i for r in R for i in r["issues"]];N=len(I)
print("repos",len(R),"of",d["reposSeen"],"seen; issues",N,"; read",d["read"])
for k,l in (("answerHours","team, strict"),("contributorHours","team or anybody with code in the repo"),("humanHours","any person")):
    a=[i[k] for i in I if i[k] is not None]
    print(f"{l}: answered {len(a)} = {100*len(a)/N:.0f}%; within a day {100*sum(x<=24 for x in a)/N:.0f}%, a week {100*sum(x<=168 for x in a)/N:.0f}%; median of the answered {st.median(a):.1f} h; after a week without: later {100*sum(x>168 for x in a)/max(1,N-sum(x<=168 for x in a)):.0f}%")
    s=[sum(i[k] is not None for i in r["issues"])/len(r["issues"]) for r in R]
    print("   repos: median share",round(st.median(s),2),"under 25%:",sum(x<.25 for x in s),"75% or more:",sum(x>=.75 for x in s))
no=[i for i in I if i["humanHours"] is None]
print("no word from any person:",len(no),f"{100*len(no)/N:.0f}%","still open:",sum(not i["closed"] for i in no),"closed by",collections.Counter(i["closedBy"] for i in no if i["closed"]),"bot spoke:",sum(i["bot"] for i in no))
nc=[i for i in I if i["contributorHours"] is None]
print("generous unanswered:",len(nc),"open",sum(not i["closed"] for i in nc),collections.Counter(i["closedBy"] for i in nc if i["closed"]))
eq=[ (lambda x: sum(i["contributorHours"] is not None for i in x)/len(x))(r["issues"]) for r in R]
print("mean over repos (each repo weighs the same), generous:",round(st.mean(eq),2))
