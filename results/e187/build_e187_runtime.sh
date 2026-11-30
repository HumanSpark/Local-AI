#!/usr/bin/env bash
# E187: CIRU Halo v1.7.0 runtime prefix (Inkling Unbound v3 bundle), mirroring install.sh but reusing E172's venv/deps/transformers and
# excluding both prebuilt binaries (JIT .so from shipped .hip; stock SDK ROCr via E172's rocr-env.sh).
set -euo pipefail
PKG=/opt/models/staging/inkling-unbound-v3-halo
OLD=/home/bench/ciru-e172
NEW=/home/bench/ciru-e187
P=$NEW/prefix
[[ ! -e $NEW ]] || { echo "exists: $NEW"; exit 2; }
mkdir -p $P
echo "[1/5] package checksums (excluding the two prebuilt binaries we did not fetch)"
(cd $PKG && grep -v -E 'scripts/rocm/(hip_inkling_.*\.so|libhsa-runtime64\.so\.1)$' MANIFEST.sha256 | sha256sum --quiet -c -)
echo "[2/5] vLLM fork b1dcc9e6 source"
git init --quiet $P/vllm-src
timeout 600 git -C $P/vllm-src fetch --quiet --depth 1 https://github.com/ciru-ai/vllm.git b1dcc9e6f4b1fadc3a6a21c96b8e449de81238d6
git -C $P/vllm-src checkout --quiet --detach FETCH_HEAD
[[ $(git -C $P/vllm-src rev-parse HEAD) == b1dcc9e6f4b1fadc3a6a21c96b8e449de81238d6 ]]
echo "[3/5] transformers 6173a2f6 (copy of E172's, same pin)"
[[ $(git -C $OLD/prefix/transformers-src rev-parse HEAD) == 6173a2f679ff4ed393afc499aefc569da7e68bc1 ]]
cp -a $OLD/prefix/transformers-src $P/transformers-src
echo "[4/5] overlay + wheel native extensions"
cp -a $PKG/overlay/vllm/. $P/vllm-src/vllm/
SITE=$($OLD/venv/bin/python -c 'import importlib.metadata as m,pathlib;print(pathlib.Path(m.distribution("vllm").locate_file("vllm")).resolve())')
for f in "$SITE"/*.so "$SITE/_version.py" "$SITE/vllm-rs"; do [[ -e $f ]] && ln -s -- "$f" $P/vllm-src/vllm/; done
echo "[5/5] scripts, E172 stock-ROCr rocr-env.sh, launcher"
cp -a $PKG/scripts $P/scripts; chmod +x $P/scripts/serve.sh
# E187: this bundle was fetched in full, so drop the two prebuilt binaries from the PREFIX copy (kept in the bundle) to match E186
rm -f -- $P/scripts/rocm/hip_inkling_gfx1151_*.so $P/scripts/rocm/libhsa-runtime64.so.1
cp -a $P/scripts/rocm/rocr-env.sh $P/scripts/rocm/rocr-env.sh.orig
cp -a $OLD/prefix/scripts/rocm/rocr-env.sh $P/scripts/rocm/rocr-env.sh
sed -i 's/excluded by E172 prereg/excluded by E172\/E186\/E187 prereg/' $P/scripts/rocm/rocr-env.sh
ls $P/scripts/rocm/ | grep -E '\.so' && { echo "prebuilt binary present - abort"; exit 3; }
cp -a $PKG/LICENSE $PKG/NOTICE $P/
printf '#!/usr/bin/env bash\nexec %q --overlay %q --transformers-src %q --transformers-deps %q --python %q "$@"\n' \
  $P/scripts/serve.sh $P/vllm-src $P/transformers-src/src $OLD/deps $OLD/venv/bin/python > $P/serve.sh
chmod +x $P/serve.sh
$OLD/venv/bin/python -c 'from importlib.metadata import version as v;print({p:v(p) for p in ["vllm","torch","triton","huggingface-hub","safetensors"]})'
echo DONE
