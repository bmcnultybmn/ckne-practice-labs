#!/usr/bin/env python3
import urllib.request,urllib.parse,json,sys,time,math,pathlib
answers=["up{job=\"node-exporter\"}","up{job=\"node-exporter\",instance=\"node-a\"}","node_cpu_seconds_total{mode=\"idle\"}","node_network_receive_bytes_total{device=~\"eth.*\"}","node_network_transmit_bytes_total{device!=\"lo\"}","count(up{job=\"node-exporter\"})","sum(node_memory_MemTotal_bytes)","node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes","100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)","(100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) > 60","rate(node_network_receive_bytes_total[1m])","sum by(instance)(rate(node_network_transmit_bytes_total{device=\"eth0\"}[1m]))","8 * sum by(instance)(rate(node_network_receive_bytes_total{device!=\"lo\"}[1m]))","increase(node_network_receive_bytes_total{device=\"eth0\"}[1m])","100 * (1 - avg by(instance)(rate(node_cpu_seconds_total{mode=\"idle\"}[1m])))","topk(1,100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes))","avg_over_time(node_memory_MemAvailable_bytes[1m])","count by(instance,mode)(node_cpu_seconds_total)","100 * rate(node_network_receive_errs_total{device=\"eth0\"}[1m]) / rate(node_network_receive_packets_total{device=\"eth0\"}[1m])","(100 * (1 - avg by(instance)(rate(node_cpu_seconds_total{mode=\"idle\"}[1m]))) > 30) and on(instance) ((100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) > 60)"]
def query(q,t):
 url='http://127.0.0.1:9090/api/v1/query?'+urllib.parse.urlencode({'query':q,'time':t})
 with urllib.request.urlopen(url,timeout=15) as f: r=json.load(f)
 if r['status']!='success': raise ValueError(r)
 if r['data']['resultType']!='vector': raise ValueError('Expected instant vector')
 return {tuple(sorted((k,v) for k,v in x['metric'].items() if k!='__name__')):float(x['value'][1]) for x in r['data']['result']}
try:
 n=int(sys.argv[1])
 if not 1<=n<=20: raise ValueError('Exercise must be 01–20')
 q=pathlib.Path(f'{n:02}.promql').read_text().strip()
 t=time.time()
 expected=query(answers[n-1],t)
 if not expected: raise ValueError('Reference result empty: check scrape health and allow samples to accumulate')
 actual=query(q,t)
 ok=actual.keys()==expected.keys() and all(math.isclose(actual[k],v,rel_tol=0.0001,abs_tol=1e-8) for k,v in expected.items())
 print(('PASS' if ok else 'FAIL')+f': exercise {n:02} — '+('matching labels and values' if ok else 'result differs from expected'))
 sys.exit(0 if ok else 1)
except Exception as e:
 print('ERROR:',e);sys.exit(2)
