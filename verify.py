"""Запуск psql и сравнение фактических планов по пяти повторам."""
import json, statistics, subprocess, os
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
out = Path('results')
out.mkdir(exist_ok=True)
sql = Path('run.sql').read_text()
plan = 'EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM daily_top;'
bench = Path('sql/06_plan.sql').read_text()
for stage in ('before','after'):
    cmd = '\n'.join('\\o results/'+stage+str(i)+'.json\nEXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) SELECT * FROM daily_top;\n\\o' for i in range(5))
    bench = bench.replace(plan,cmd,1)
sql = sql.replace(r'\ir sql/06_plan.sql',bench)
res = subprocess.run(['psql','-XAt','-d',os.getenv('PGDATABASE','postgres'),'-f','-'],
                     input=sql,text=True,stdout=subprocess.PIPE,check=True)
(out/'queries.txt').write_text(res.stdout)
assert 'PASS' in res.stdout
def nodes(p):
    yield p
    for child in p.get('Plans',[]):
        yield from nodes(child)
report=['## Проверки пройдены','', '|Индекс|Медиана, мс|Доступ к orders|Строк получено / отброшено|Блоки hit + read (весь запрос)|','|---|---:|---|---:|---:|']
times=[]
for stage,label in [('before','Нет'),('after','Есть')]:
    runs=[json.loads((out/f'{stage}{i}.json').read_text())[0] for i in range(5)]
    r=sorted(runs,key=lambda x:x['Execution Time'])[2]
    times.append(r['Execution Time'])
    root=r['Plan']
    scan=next(n for n in nodes(root) if n.get('Relation Name')=='orders')
    report.append(f"|{label}|{times[-1]}|{scan['Node Type']}|{scan['Actual Rows']} / {scan.get('Rows Removed by Filter',0)}|{root['Shared Hit Blocks']+root['Shared Read Blocks']}|")
report.extend(['',f'Изменение времени после индекса {100*(times[1]/times[0]-1):+.1f} %. Отрицательное значение означает ускорение.'])
summary='\n'.join(report)
(out/'summary.md').write_text(summary)
print(summary)
