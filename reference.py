"""Независимый расчёт по формулам генератора, без подключения к СУБД."""
from datetime import date, timedelta
from collections import Counter
top = Counter()
n = revenue = margin = daily = 0
for i in range(1,60001):
    if i%10 < 2:
        continue
    day = date(2025,1,1)+timedelta(days=(73*i+i//29)%700)
    daily += day == date(2026,9,15)
    for j in (0,1):
        p = 1+(i+i//11+7*j)%30
        t = 1+(i%13)/4
        sale = t*(50000+p*1200+i%700)
        gain = sale-t*(42000+p*1000)
        revenue += sale
        margin += gain
        n += 1
        if day == date(2026,9,15):
            top[p] += gain
print(n,revenue,margin,daily,top.most_common(5))
