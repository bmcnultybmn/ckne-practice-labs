import json, os, pathlib, subprocess, tempfile, unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
class Runner(unittest.TestCase):
    def cli(self,*args,env=None):
        return subprocess.run([str(ROOT/'lab.sh'),*args],text=True,capture_output=True,env=env)
    def test_catalogue(self):
        r=self.cli('list');self.assertEqual(r.returncode,0);self.assertEqual(len(r.stdout.splitlines()),22)
    def test_question_no_answer(self):
        r=self.cli('question','09');self.assertEqual(r.returncode,0);self.assertIn('Repair its selector',r.stdout);self.assertNotIn('kubectl patch',r.stdout)
    def test_mutation_requires_confirmation(self):
        self.assertNotEqual(self.cli('setup','09').returncode,0)
    def test_mocked_partial_and_complete(self):
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)/'kubectl'
            p.write_text('''#!/bin/bash
case "$*" in
  "config current-context") echo mock-ckne;;
  "get --raw=/readyz --request-timeout=5s") echo ok;;
  *"get svc web"*"selector.app"*) echo web;;
  *"get svc web"*"targetPort"*) echo "${MOCK_PORT:-81}";;
  *"get endpointslice"*) echo '{"items":[{"endpoints":[{"conditions":{"ready":true}}]}]}';;
  *"exec allowed"*) if [[ $MOCK_PORT == 80 ]]; then echo OK; else exit 1; fi;;
  *) echo unexpected "$*" >&2; exit 1;;
esac
''');p.chmod(0o755)
            env={**os.environ,'PATH':d+':'+os.environ['PATH'],'MOCK_PORT':'81'}
            r=self.cli('check','09',env=env); self.assertEqual(r.returncode,1,r.stdout+r.stderr);self.assertIn('Completed: 2/4 | Remaining: 2',r.stdout)
            env['MOCK_PORT']='80';r=self.cli('check','09',env=env);self.assertEqual(r.returncode,0,r.stdout+r.stderr);self.assertIn('Completed: 4/4 | Remaining: 0',r.stdout)
    def test_all_metadata(self):
        for p in (ROOT/'exercises').glob('[0-9]*'):
            m=json.loads((p/'lab.json').read_text());self.assertGreaterEqual(len(m['checks']),3)
            for c in m['checks']: subprocess.run(['bash','-n','-c',c['command']],check=True)
            for f in p.glob('*.sh'): subprocess.run(['bash','-n',str(f)],check=True)
if __name__=='__main__':unittest.main()
