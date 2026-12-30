# python3 maj_matieres.py journal.txt : lit les numéros rendus par l'envoi « matieres », met à jour matieres.json et la table MATIERES de Hud.client.luau
import json,os,re,subprocess,sys
sys.path.insert(0,'.')
J=json.load(open('matieres.json')) if os.path.exists('matieres.json') else {}
for f in sys.argv[1:]:J.update({n:i for n,i in re.findall(r'matiere_(\w+) = (\d+)',open(f).read())})
json.dump(J,open('matieres.json','w'),indent=1)
T={n:t for n,t in re.findall(r'"(\w+)": \("\w+", "\w+", (\([\d, ]+\))',open('matieres.py').read())}
src=dict(re.findall(r'(\w+_\w+):\[\d+,\d+,"(\w+)"',open('matieres_modele.mjs').read()))
s=subprocess.run(['node','matieres_modele.mjs'],capture_output=True,text=True,check=True).stdout
L={}
for v,ids in re.findall(r'(\w+) = \{ ([\d, ]+) \}',s):
    plan,m=v.split('_');L.setdefault(plan,[]).append('\t\t%s = { { %s }, %s },'%(m,T[src[v]].strip('()'),ids))
t=''.join('\t%s = {\n%s\n\t},\n'%(p,'\n'.join(l)) for p,l in L.items())
p='../Hud.client.luau';h=open(p).read()
h=re.sub(r'(\nlocal MATIERES = \{\n).*?(\n?\}\ntask\.spawn)',lambda m:m[1]+t+'}\ntask.spawn',h,count=1,flags=re.S);open(p,'w').write(h);print(t)
