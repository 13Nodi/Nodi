#!/usr/bin/env bash
# Builds Nodi (NODI), a Litecoin v0.21.5.8 fork. Usage: bash nodi.sh
set -euo pipefail

sudo apt-get update
sudo apt-get install -y git build-essential libtool autotools-dev automake pkg-config bsdmainutils python3 \
  libevent-dev libboost-system-dev libboost-filesystem-dev libboost-test-dev libboost-thread-dev \
  libfmt-dev libssl-dev libdb++-dev libsqlite3-dev

[ -d "$HOME/nodi" ] || git clone --depth 1 --branch v0.21.5.8 https://github.com/litecoin-project/litecoin.git "$HOME/nodi"
cd "$HOME/nodi"
git checkout -q -- src

python3 - <<'PY'
import re
p='src/chainparams.cpp'; s=open(p,encoding='utf-8').read()
a=s.index('class CMainParams'); b=s.index('class CTestNetParams'); m=s[a:b]
def sub(pat,new):
    global m
    m,n=re.subn(pat,lambda _:new,m,count=1,flags=re.S)
    assert n==1,pat
sub(r'nSubsidyHalvingInterval = \d+','nSubsidyHalvingInterval = 210000')
for k in ['BIP16Height','BIP34Height','BIP65Height','BIP66Height','CSVHeight','SegwitHeight','MinBIP9WarningHeight']:
    sub(r'consensus\.'+k+r' = \d+;[^\n]*','consensus.%s = 1;'%k)
sub(r'consensus\.BIP34Hash = [^\n]*','consensus.BIP34Hash = uint256();')
sub(r'consensus\.nMinimumChainWork = [^\n]*','consensus.nMinimumChainWork = uint256();')
sub(r'consensus\.defaultAssumeValid = [^\n]*','consensus.defaultAssumeValid = uint256();')
for i,v in enumerate(['0xce','0xf0','0xd1','0xe9']):
    sub(r'pchMessageStart\[%d\] = 0x\w+;'%i,'pchMessageStart[%d] = %s;'%(i,v))
sub(r'nDefaultPort = \d+','nDefaultPort = 9433')
sub(r'm_assumed_blockchain_size = \d+','m_assumed_blockchain_size = 1')
sub(r'm_assumed_chain_state_size = \d+','m_assumed_chain_state_size = 1')
sub(r'genesis = CreateGenesisBlock\([^\n]*',
 'genesis = CreateGenesisBlock("Nodi genesis 29/Dec/2026 - a river starts with one drop", CScript() << ParseHex("040184710fa689ad5023690c80f3a49c8f13f8d45b8c857fbcbc8bc4a8e4d3eb4b10f4d4604fa08dce601aaf0f470216fe1b51850b4acf21b179c45070ac7b03a9") << OP_CHECKSIG, 1798502400, 3237056, 0x1e0ffff0, 1, 50 * COIN);')
sub(r'hashGenesisBlock == uint256S\("0x\w+"\)','hashGenesisBlock == uint256S("0xe5349774eba9c8e3ef7f62d7890b7e0d787e8c533dd0a69ea0c08956f7a20680")')
sub(r'hashMerkleRoot == uint256S\("0x\w+"\)','hashMerkleRoot == uint256S("0xde46e848b84139e5c16d7022a2373f3e4aa7c658ed017209c309f88a30c13028")')
m=re.sub(r'\n\s*vSeeds\.emplace_back\([^\n]*','',m)
sub(r'PUBKEY_ADDRESS\] = [^\n]*','PUBKEY_ADDRESS] = std::vector<unsigned char>(1,53);')
sub(r'SECRET_KEY\] = [^\n]*','SECRET_KEY] =     std::vector<unsigned char>(1,181);')
sub(r'bech32_hrp = "ltc"','bech32_hrp = "nodi"')
sub(r'mweb_hrp = "ltcmweb"','mweb_hrp = "nodimweb"')
sub(r'vFixedSeeds = [^\n]*','vFixedSeeds.clear();')
sub(r'checkpointData = \{.*?\n        \};','checkpointData = {\n            {\n                {0, consensus.hashGenesisBlock},\n            }\n        };')
sub(r'chainTxData = ChainTxData\{.*?\};','chainTxData = ChainTxData{0, 0, 0};')
open(p,'w',encoding='utf-8').write(s[:a]+m+s[b:])
def rep(p,x,y):
    t=open(p,encoding='utf-8').read(); assert x in t,p; open(p,'w',encoding='utf-8').write(t.replace(x,y,1))
rep('src/amount.h','MAX_MONEY = 84000000 * COIN','MAX_MONEY = 21000000 * COIN')
rep('src/policy/feerate.h','CURRENCY_UNIT = "LTC"','CURRENCY_UNIT = "NODI"')
PY

./autogen.sh
./configure --with-incompatible-bdb --without-gui --disable-tests --disable-bench
make -j"$(nproc)"
echo "BUILD OK"
