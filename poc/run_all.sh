#!/usr/bin/env bash
# Carga SINTÉTICA e idêntica para comparar executores (CircleCI, Buildkite, Blacksmith, ...). Sem dados reais, sem segredos, sem código privado.
# Cada seção imprime seu tempo; no fim, o resumo (hardware, versões e tempos) é uma linha por seção, fácil de comparar.
set -uo pipefail
T0=$(date +%s)
sec() { local n="$1"; shift; local s=$(date +%s); "$@"; local rc=$?; echo "SECAO|$n|rc=$rc|$(( $(date +%s) - s ))s"; }

hardware() {
  echo "vCPU: $(nproc)"; free -m | sed -n 2p; df -h . | tail -1 | awk '{print "disco livre: "$4}'
  echo "kernel: $(uname -r)"; echo "executor: ${EXECUTOR_NAME:-desconhecido}"
}
python_calc() {
  python3 --version
  python3 - <<'PY'
import math, statistics, time
t=time.time(); xs=[math.sin(i)*math.sqrt(i+1) for i in range(2_000_000)]
print('estatística sintética: média=%.4f desvio=%.4f em %.2fs' % (statistics.fmean(xs[:100000]), statistics.pstdev(xs[:100000]), time.time()-t))
PY
}
node_calc() { node -v; node -e "let s=0;for(let i=0;i<5e7;i++)s+=Math.sqrt(i);console.log('node soma='+s.toFixed(0))"; }
docker_check() { if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then docker --version; else echo "docker indisponível neste executor"; return 3; fi; }
postgres_check() {
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    docker run --rm -d --name pgpoc -e POSTGRES_PASSWORD=poc -p 55432:5432 postgres:18 >/dev/null && sleep 6
    docker exec pgpoc psql -U postgres -tAc "select 'postgres ' || current_setting('server_version')"
    docker exec pgpoc psql -U postgres -tAc "create table t as select g from generate_series(1,200000) g; select count(*) from t"
    docker rm -f pgpoc >/dev/null
  elif command -v psql >/dev/null 2>&1; then psql --version; else echo "sem docker nem psql: PostgreSQL não testado"; return 3; fi
}
playwright_check() {
  command -v node >/dev/null 2>&1 || { echo "sem node"; return 3; }
  ( cd poc/pw && npm i --silent --no-audit --no-fund playwright@1.64.1 && npx playwright install --with-deps chromium >/dev/null 2>&1; node poc.mjs )
}

echo "== INICIO $(date -u +%FT%TZ)"
sec hardware hardware
sec python python_calc
sec node node_calc
sec docker docker_check
sec postgres postgres_check
sec playwright playwright_check
echo "== TOTAL $(( $(date +%s) - T0 ))s"
