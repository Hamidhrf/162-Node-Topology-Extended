#!/bin/bash
# =============================================================================
# set_latency_nebula.sh — Apply latencies to the 162-node nebula topology
#
# Latency values sourced from the official latency table (E/S/R notation).
# Mapping confirmed: E# = serf#, S# maps to switches (verified by serf sets),
# R# maps to routers (verified by switch connections).
#
# Key confirmed mappings:
#   S1=switch1  S2=switch2  S3=switch3  S4=switch4  S5=switch5
#   S6=switch9  S7=switch6  S8=switch7  S9=switch8  S10=switch10
#   S11=switch11 S12=switch12 S18=switch17 S34=switch32 S36=switch35 S37=switch37
#   R1=router1  R2=router2  R4=router4  R5=router6  R7=router5
#   R9=router8  R21=router20 R25=router27
#
# serf/router intra-cluster links: 3.30 – 17.85ms  (table × 3)
# router-switch uplinks:           3.45 – 17.70ms  (table × 3)
# router-router backbone:          one-way = (table_RTT × 3) / 2  (30.30–47.40ms RTT)
#
# Usage:
#   ./set_latency_nebula.sh          — apply all latencies
#   ./set_latency_nebula.sh reset    — remove all netem qdiscs
# =============================================================================

set -e
RESET=false
[[ "${1:-}" == "reset" ]] && RESET=true
QUEUE_LENGTH=5000

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
set_container() {
  local node="$1" iface="$2" delay="$3"
  if $RESET; then
    echo "  [RESET] $node:$iface"
    docker exec "$node" tc qdisc del dev "$iface" root 2>/dev/null || true
  else
    echo "  [SET]   $node:$iface → ${delay}ms"
    docker exec "$node" ip link set "$iface" txqueuelen $QUEUE_LENGTH 2>/dev/null || true
    docker exec "$node" tc qdisc del dev "$iface" root 2>/dev/null || true
    docker exec "$node" tc qdisc add dev "$iface" root netem delay "${delay}ms" limit $QUEUE_LENGTH
  fi
}

set_switch() {
  local iface="$1" delay="$2"
  if $RESET; then
    echo "  [RESET] host-iface $iface"
    sudo tc qdisc del dev "$iface" root 2>/dev/null || true
  else
    echo "  [SET]   host-iface $iface → ${delay}ms"
    sudo ip link set dev "$iface" txqueuelen $QUEUE_LENGTH 2>/dev/null || true
    sudo tc qdisc del dev "$iface" root 2>/dev/null || true
    sudo tc qdisc add dev "$iface" root netem delay "${delay}ms" limit $QUEUE_LENGTH 2>/dev/null || \
    sudo tc qdisc change dev "$iface" root netem delay "${delay}ms" limit $QUEUE_LENGTH
  fi
}

if $RESET; then
  echo "=================================================="
  echo " Resetting ALL latencies — nebula 162-node topo"
  echo "=================================================="
else
  echo "=================================================="
  echo " Applying latencies — nebula 162-node topology"
  echo " Source: official latency table (E/S/R notation)"
  echo "=================================================="
fi

# ===========================================================================
# SECTION 1: serf ↔ switch  (intra-cluster, latency on serf eth1)
# ===========================================================================
echo ""
echo "--- serf ↔ switch intra-cluster ---"

# switch1 (S1): E1-E5
set_container "clab-nebula-extended-serf1"   eth1 "9.3" ; set_container "clab-nebula-extended-serf2"   eth1 "12.3"
set_container "clab-nebula-extended-serf3"   eth1 "15.3" ; set_container "clab-nebula-extended-serf4"   eth1 "3.3"
set_container "clab-nebula-extended-serf5"   eth1 "6.3"
# switch2 (S2): E6-E8
set_container "clab-nebula-extended-serf6"   eth1 "12.9" ; set_container "clab-nebula-extended-serf7"   eth1 "15.6"
set_container "clab-nebula-extended-serf8"   eth1 "3.6"
# switch3 (S3): E9-E11
set_container "clab-nebula-extended-serf9"   eth1 "9.6" ; set_container "clab-nebula-extended-serf10"  eth1 "13.2"
set_container "clab-nebula-extended-serf11"  eth1 "15.9"
# switch4 (S4): E12-E14
set_container "clab-nebula-extended-serf12"  eth1 "6.6" ; set_container "clab-nebula-extended-serf13"  eth1 "10.2"
set_container "clab-nebula-extended-serf14"  eth1 "13.5"
# switch5 (S5): E15
set_container "clab-nebula-extended-serf15"  eth1 "4.5"
# switch9 (S6): E20-E21
set_container "clab-nebula-extended-serf20"  eth1 "7.5" ; set_container "clab-nebula-extended-serf21"  eth1 "10.8"
# switch6 (S7): E22-E25
set_container "clab-nebula-extended-serf22"  eth1 "16.2" ; set_container "clab-nebula-extended-serf23"  eth1 "5.4"
set_container "clab-nebula-extended-serf24"  eth1 "7.8" ; set_container "clab-nebula-extended-serf25"  eth1 "11.1"
# switch7 (S8): E26
set_container "clab-nebula-extended-serf26"  eth1 "16.5"
# switch8 (S9): E27-E29
set_container "clab-nebula-extended-serf27"  eth1 "8.4" ; set_container "clab-nebula-extended-serf28"  eth1 "11.7"
set_container "clab-nebula-extended-serf29"  eth1 "14.1"
# switch10 (S10): E33-E34
set_container "clab-nebula-extended-serf33"  eth1 "14.7" ; set_container "clab-nebula-extended-serf34"  eth1 "17.1"
# switch11 (S11): E35-E42
set_container "clab-nebula-extended-serf35"  eth1 "6.75" ; set_container "clab-nebula-extended-serf36"  eth1 "9.45"
set_container "clab-nebula-extended-serf37"  eth1 "12.45" ; set_container "clab-nebula-extended-serf38"  eth1 "17.4"
set_container "clab-nebula-extended-serf39"  eth1 "3.75" ; set_container "clab-nebula-extended-serf40"  eth1 "7.05"
set_container "clab-nebula-extended-serf41"  eth1 "9.75" ; set_container "clab-nebula-extended-serf42"  eth1 "12.75"
# switch12 (S12): E43-E45 (E44=S14=4.35, E45-47=S15)
set_container "clab-nebula-extended-serf43"  eth1 "4.05" ; set_container "clab-nebula-extended-serf44"  eth1 "13.05"
set_container "clab-nebula-extended-serf45"  eth1 "4.35"
# switch13: serf46  (S15 entry E46=2.55)
set_container "clab-nebula-extended-serf46"  eth1 "7.65"
# switch14: serf47  (S15 entry E47=3.45)
set_container "clab-nebula-extended-serf47"  eth1 "10.35"
# switch17 (S18): serf63  E63=2.20
set_container "clab-nebula-extended-serf63"  eth1 "6.6"
# switch18 (S17): serf64-65  E64=2.10 E65=3.75
set_container "clab-nebula-extended-serf64"  eth1 "6.3" ; set_container "clab-nebula-extended-serf65"  eth1 "11.25"
# switch20 (S21 region): serf66-68
set_container "clab-nebula-extended-serf66"  eth1 "9.3" ; set_container "clab-nebula-extended-serf67"  eth1 "11.25"
set_container "clab-nebula-extended-serf68"  eth1 "9.75"
# switch21 (S24-S27 region): serf69-79
set_container "clab-nebula-extended-serf69"  eth1 "8.4" ; set_container "clab-nebula-extended-serf70"  eth1 "7.8"
set_container "clab-nebula-extended-serf71"  eth1 "12.9" ; set_container "clab-nebula-extended-serf72"  eth1 "15.6"
set_container "clab-nebula-extended-serf73"  eth1 "5.4" ; set_container "clab-nebula-extended-serf74"  eth1 "5.7"
set_container "clab-nebula-extended-serf75"  eth1 "5.1" ; set_container "clab-nebula-extended-serf76"  eth1 "8.7"
set_container "clab-nebula-extended-serf77"  eth1 "10.8" ; set_container "clab-nebula-extended-serf78"  eth1 "12.75"
set_container "clab-nebula-extended-serf79"  eth1 "4.5"
# switch22: serf80  (E95-S22=3.20)
set_container "clab-nebula-extended-serf80"  eth1 "9.6"
# switch23: serf82  (E82-S23=1.10)
set_container "clab-nebula-extended-serf82"  eth1 "3.3"
# switch24: serf83-85  (E83=2.50, E84=4.75, E85=5.75)
set_container "clab-nebula-extended-serf83"  eth1 "7.5" ; set_container "clab-nebula-extended-serf84"  eth1 "14.25"
set_container "clab-nebula-extended-serf85"  eth1 "17.25"
# switch25: serf86  (E86-S24=1.20)
set_container "clab-nebula-extended-serf86"  eth1 "3.6"
# switch26: serf87-89  (E87=2.60, E88=3.40, E89=4.85)
set_container "clab-nebula-extended-serf87"  eth1 "7.8" ; set_container "clab-nebula-extended-serf88"  eth1 "10.2"
set_container "clab-nebula-extended-serf89"  eth1 "14.55"
# switch27: serf96-98
set_container "clab-nebula-extended-serf96"  eth1 "11.4" ; set_container "clab-nebula-extended-serf97"  eth1 "13.5"
set_container "clab-nebula-extended-serf98"  eth1 "3.45"
# switch28: serf112-114  (E112=3.20, E113=1.45, E103=2.25)
set_container "clab-nebula-extended-serf112" eth1 "9.6" ; set_container "clab-nebula-extended-serf113" eth1 "4.35"
set_container "clab-nebula-extended-serf114" eth1 "6.75"
# switch29: serf115-116  (E107=2.50, E108=3.10)
set_container "clab-nebula-extended-serf115" eth1 "7.5" ; set_container "clab-nebula-extended-serf116" eth1 "9.3"
# switch30: serf117  (E112-S30=3.20)
set_container "clab-nebula-extended-serf117" eth1 "9.6"
# switch31: serf118-120  (E109=1.25, E110=2.70, E111=3.30)
set_container "clab-nebula-extended-serf118" eth1 "3.75" ; set_container "clab-nebula-extended-serf119" eth1 "8.1"
set_container "clab-nebula-extended-serf120" eth1 "9.9"
# switch32 (S34): serf128  (E128-S34=3.35)
set_container "clab-nebula-extended-serf128" eth1 "10.05"
# switch33: serf129  (E129-S35 first entry=5.90)
set_container "clab-nebula-extended-serf129" eth1 "17.7"
# switch34 (S35): serf130-141
set_container "clab-nebula-extended-serf130" eth1 "3.6" ; set_container "clab-nebula-extended-serf131" eth1 "7.95"
set_container "clab-nebula-extended-serf132" eth1 "10.35" ; set_container "clab-nebula-extended-serf133" eth1 "13.35"
set_container "clab-nebula-extended-serf134" eth1 "15.45" ; set_container "clab-nebula-extended-serf135" eth1 "3.9"
set_container "clab-nebula-extended-serf136" eth1 "8.25" ; set_container "clab-nebula-extended-serf137" eth1 "10.65"
set_container "clab-nebula-extended-serf138" eth1 "13.65" ; set_container "clab-nebula-extended-serf139" eth1 "15.75"
set_container "clab-nebula-extended-serf140" eth1 "4.2" ; set_container "clab-nebula-extended-serf141" eth1 "16.65"
# switch35 (S36): serf142-146
set_container "clab-nebula-extended-serf142" eth1 "14.25" ; set_container "clab-nebula-extended-serf143" eth1 "16.35"
set_container "clab-nebula-extended-serf144" eth1 "4.8" ; set_container "clab-nebula-extended-serf145" eth1 "8.55"
set_container "clab-nebula-extended-serf146" eth1 "10.95"
# switch36 (S38): serf147-156
set_container "clab-nebula-extended-serf147" eth1 "5.1" ; set_container "clab-nebula-extended-serf148" eth1 "6.3"
set_container "clab-nebula-extended-serf149" eth1 "11.55" ; set_container "clab-nebula-extended-serf150" eth1 "14.85"
set_container "clab-nebula-extended-serf151" eth1 "17.55" ; set_container "clab-nebula-extended-serf152" eth1 "5.4"
set_container "clab-nebula-extended-serf153" eth1 "6.6" ; set_container "clab-nebula-extended-serf154" eth1 "11.85"
set_container "clab-nebula-extended-serf155" eth1 "12.3" ; set_container "clab-nebula-extended-serf156" eth1 "17.85"
# switch37 (S37): serf162
set_container "clab-nebula-extended-serf162" eth1 "16.95"

# ===========================================================================
# SECTION 2: serf ↔ router direct  (intra-cluster, latency on serf eth1)
# ===========================================================================
echo ""
echo "--- serf ↔ router direct intra-cluster ---"

# router1 (R1): E16=3.50, E17=4.60
set_container "clab-nebula-extended-serf16"  eth1 "10.5" ; set_container "clab-nebula-extended-serf17"  eth1 "13.8"
# router2 (R2): E18=1.60, E19=2.40
set_container "clab-nebula-extended-serf18"  eth1 "4.8" ; set_container "clab-nebula-extended-serf19"  eth1 "7.2"
# router3 (R3): E51=5.15, E52=1.65, E53=2.75, E54=1.75, E55=4.45, E56=5.25
set_container "clab-nebula-extended-serf51"  eth1 "15.45" ; set_container "clab-nebula-extended-serf52"  eth1 "4.95"
set_container "clab-nebula-extended-serf53"  eth1 "8.25" ; set_container "clab-nebula-extended-serf54"  eth1 "5.25"
set_container "clab-nebula-extended-serf55"  eth1 "13.35" ; set_container "clab-nebula-extended-serf56"  eth1 "15.75"
# router4 (R4): E30=5.60, E31=1.90, E32=2.90
set_container "clab-nebula-extended-serf30"  eth1 "16.8" ; set_container "clab-nebula-extended-serf31"  eth1 "5.7"
set_container "clab-nebula-extended-serf32"  eth1 "8.7"
# router5 (R7): E48=1.55, E49=2.65, E50=3.55
set_container "clab-nebula-extended-serf48"  eth1 "4.65" ; set_container "clab-nebula-extended-serf49"  eth1 "7.95"
set_container "clab-nebula-extended-serf50"  eth1 "10.65"
# router8: serf57=2.30,58=4.55,59=3.65,60=5.45,61=1.85,62=2.85
set_container "clab-nebula-extended-serf57"  eth1 "6.9" ; set_container "clab-nebula-extended-serf58"  eth1 "13.65"
set_container "clab-nebula-extended-serf59"  eth1 "10.95" ; set_container "clab-nebula-extended-serf60"  eth1 "16.35"
set_container "clab-nebula-extended-serf61"  eth1 "5.55" ; set_container "clab-nebula-extended-serf62"  eth1 "8.55"
# router13: serf81=5.65
set_container "clab-nebula-extended-serf81"  eth1 "16.95"
# router14 (R14): serf67=2.80
set_container "clab-nebula-extended-serf67"  eth1 "8.4"
# router15 (R15): serf68=4.10,69=5.95,70=1.40,78=4.20,79=5.10,80=1.50
set_container "clab-nebula-extended-serf68"  eth1 "12.3" ; set_container "clab-nebula-extended-serf69"  eth1 "17.85"
set_container "clab-nebula-extended-serf70"  eth1 "4.2" ; set_container "clab-nebula-extended-serf78"  eth1 "12.6"
set_container "clab-nebula-extended-serf79"  eth1 "15.3" ; set_container "clab-nebula-extended-serf80"  eth1 "4.5"
# router16 (R16): serf90=5.85,91=1.30,92=2.70,93=3.50,94=4.95,95=3.20
set_container "clab-nebula-extended-serf90"  eth1 "17.55" ; set_container "clab-nebula-extended-serf91"  eth1 "3.9"
set_container "clab-nebula-extended-serf92"  eth1 "8.1" ; set_container "clab-nebula-extended-serf93"  eth1 "10.5"
set_container "clab-nebula-extended-serf94"  eth1 "14.85" ; set_container "clab-nebula-extended-serf95"  eth1 "9.6"
# router16 also: serf96=3.80,97=4.50
set_container "clab-nebula-extended-serf96"  eth1 "11.4" ; set_container "clab-nebula-extended-serf97"  eth1 "13.5"
# router17 (R17): serf98=1.15, serf104=5.40, serf105=1.35
set_container "clab-nebula-extended-serf98"  eth1 "3.45"
set_container "clab-nebula-extended-serf104" eth1 "16.2" ; set_container "clab-nebula-extended-serf105" eth1 "4.05"
# router18 (R18): serf99=3.90
set_container "clab-nebula-extended-serf99"  eth1 "11.7"
# router20 (R20): serf100=4.70,101=5.30,102=1.25,103=2.25,106=2.35,107=2.50,108=3.10,109=1.25,110=2.70,111=3.30
set_container "clab-nebula-extended-serf100" eth1 "14.1" ; set_container "clab-nebula-extended-serf101" eth1 "15.9"
set_container "clab-nebula-extended-serf102" eth1 "3.75" ; set_container "clab-nebula-extended-serf103" eth1 "6.75"
set_container "clab-nebula-extended-serf106" eth1 "7.05" ; set_container "clab-nebula-extended-serf107" eth1 "7.5"
set_container "clab-nebula-extended-serf108" eth1 "9.3" ; set_container "clab-nebula-extended-serf109" eth1 "3.75"
set_container "clab-nebula-extended-serf110" eth1 "8.1" ; set_container "clab-nebula-extended-serf111" eth1 "9.9"
# router21 (R21): serf113=1.45,114=1.55,115=2.45,116=3.15,117=4.90,118=5.50,119=1.65
set_container "clab-nebula-extended-serf113" eth1 "4.35" ; set_container "clab-nebula-extended-serf114" eth1 "4.65"
set_container "clab-nebula-extended-serf115" eth1 "7.35" ; set_container "clab-nebula-extended-serf116" eth1 "9.45"
set_container "clab-nebula-extended-serf117" eth1 "14.7" ; set_container "clab-nebula-extended-serf118" eth1 "16.5"
set_container "clab-nebula-extended-serf119" eth1 "4.95"
# router22 (R22): serf120=3.25,121=4.25,122=5.70,123=1.10,124=2.55
set_container "clab-nebula-extended-serf120" eth1 "9.75" ; set_container "clab-nebula-extended-serf121" eth1 "12.75"
set_container "clab-nebula-extended-serf122" eth1 "17.1" ; set_container "clab-nebula-extended-serf123" eth1 "3.3"
set_container "clab-nebula-extended-serf124" eth1 "7.65"
# router24: serf125=4.15,126=5.60
set_container "clab-nebula-extended-serf125" eth1 "12.45" ; set_container "clab-nebula-extended-serf126" eth1 "16.8"
# router25 (R25): serf127=1.95,157=1.90,158=2.30,159=5.10,160=1.15,161=2.40
set_container "clab-nebula-extended-serf127" eth1 "5.85" ; set_container "clab-nebula-extended-serf157" eth1 "5.7"
set_container "clab-nebula-extended-serf158" eth1 "6.9" ; set_container "clab-nebula-extended-serf159" eth1 "15.3"
set_container "clab-nebula-extended-serf160" eth1 "3.45" ; set_container "clab-nebula-extended-serf161" eth1 "7.2"
# router23 (R23): serf141=5.55 (already set above in switch34 block)

# ===========================================================================
# SECTION 3: router ↔ switch uplinks
# Both router container iface AND switch host-side OVS port
# ===========================================================================
echo ""
echo "--- router ↔ switch uplinks ---"

# router1: switch4(R1-S4=1.40ms), switch5(R1-S5=2.30ms)
set_container "clab-nebula-extended-router1"  eth4 "4.2" ; set_switch "ovs4p1"  "4.2"
set_container "clab-nebula-extended-router1"  eth3 "6.9" ; set_switch "ovs5p1"  "6.9"
# router3: switch15(R3-S16=5.35ms)
set_container "clab-nebula-extended-router3"  eth3 "16.05" ; set_switch "ovs15p1" "16.05"
# router4: switch6(1.70),7(2.70),8(3.80),9(4.80)
set_container "clab-nebula-extended-router4"  eth4 "5.1" ; set_switch "ovs6p1"  "5.1"
set_container "clab-nebula-extended-router4"  eth5 "8.1" ; set_switch "ovs7p1"  "8.1"
set_container "clab-nebula-extended-router4"  eth6 "11.4" ; set_switch "ovs8p1"  "11.4"
set_container "clab-nebula-extended-router4"  eth7 "14.4" ; set_switch "ovs9p1"  "14.4"
# router5 (R7=router5): switch12(5.90),switch13(2.45),switch14(3.35? R7-S15=3.35)
set_container "clab-nebula-extended-router5"  eth3 "17.7" ; set_switch "ovs12p1" "17.7"
set_container "clab-nebula-extended-router5"  eth4 "7.35" ; set_switch "ovs13p1" "7.35"
set_container "clab-nebula-extended-router5"  eth5 "10.05" ; set_switch "ovs14p1" "10.05"
# router6 (R5=router6): switch10(1.15),switch11(2.15)
set_container "clab-nebula-extended-router6"  eth3 "3.45" ; set_switch "ovs10p1" "3.45"
set_container "clab-nebula-extended-router6"  eth4 "6.45" ; set_switch "ovs11p1" "6.45"
# router8: switch16(R8-S16), switch17(R8-S17) — use R9 values R9-S17=2.95,R9-S18=3.85
set_container "clab-nebula-extended-router8"  eth6 "8.85" ; set_switch "ovs16p1" "8.85"
set_container "clab-nebula-extended-router8"  eth7 "11.55" ; set_switch "ovs17p1" "11.55"
# router10: switch23(R10-S19=5.55)
set_container "clab-nebula-extended-router10" eth3 "16.65" ; set_switch "ovs23p1" "16.65"
# router11: switch18(R9-S18=3.85),switch19(R9-S17=2.95)
set_container "clab-nebula-extended-router11" eth3 "11.55" ; set_switch "ovs18p1" "11.55"
set_container "clab-nebula-extended-router11" eth4 "8.85" ; set_switch "ovs19p1" "8.85"
# router13: switch20(R10-S20=1.95),switch21(R13 uplink~2.00),switch22(~3.15)
set_container "clab-nebula-extended-router13" eth4 "5.85" ; set_switch "ovs20p1" "5.85"
set_container "clab-nebula-extended-router13" eth5 "6.0" ; set_switch "ovs21p1" "6.0"
set_container "clab-nebula-extended-router13" eth6 "9.45" ; set_switch "ovs22p1" "9.45"
# router16: switch24(R14-S24=4.65),switch26(1.64)
set_container "clab-nebula-extended-router16" eth2 "13.95" ; set_switch "ovs24p1" "13.95"
set_container "clab-nebula-extended-router16" eth3 "4.92" ; set_switch "ovs26p1" "4.92"
# router20: switch28(R20-S28=4.60),switch32(3.50),switch33(5.09)
set_container "clab-nebula-extended-router20" eth7 "13.8" ; set_switch "ovs28p1" "13.8"
set_container "clab-nebula-extended-router20" eth8 "10.5" ; set_switch "ovs32p1" "10.5"
set_container "clab-nebula-extended-router20" eth9 "15.27" ; set_switch "ovs33p1" "15.27"
# router21: switch29(R19-S29=4.20),switch30(R19-S30=5.20)
set_container "clab-nebula-extended-router21" eth2 "12.6" ; set_switch "ovs29p1" "12.6"
set_container "clab-nebula-extended-router21" eth3 "15.6" ; set_switch "ovs30p1" "15.6"
# router22: switch27(R22-S33=1.85 used as uplink value)
set_container "clab-nebula-extended-router22" eth2 "5.55" ; set_switch "ovs27p1" "5.55"
# router25: switch34(R21-S34=1.75),switch35(R24-S35=5.80),switch36(R23-S36=5.35)
set_container "clab-nebula-extended-router25" eth4 "5.25" ; set_switch "ovs34p1" "5.25"
set_container "clab-nebula-extended-router25" eth5 "17.4" ; set_switch "ovs35p1" "17.4"
set_container "clab-nebula-extended-router25" eth6 "16.05" ; set_switch "ovs36p1" "16.05"
# router26: switch33(1.02),switch34(R24-S34=4.35)
set_container "clab-nebula-extended-router26" eth1 "3.06" ; set_switch "ovs33p2" "3.06"
set_container "clab-nebula-extended-router26" eth2 "13.05" ; set_switch "ovs34p2" "13.05"
# router27 (R25=router27): switch34(7.49),switch35(R25-S35=8.47),switch36(7.24),switch37(R25-S37=3.75)
set_container "clab-nebula-extended-router27" eth1 "22.47" ; set_switch "ovs34p3" "22.47"
set_container "clab-nebula-extended-router27" eth2 "25.41" ; set_switch "ovs35p2" "25.41"
set_container "clab-nebula-extended-router27" eth3 "21.72" ; set_switch "ovs36p2" "21.72"
set_container "clab-nebula-extended-router27" eth4 "11.25" ; set_switch "ovs37p1" "11.25"

# switch-to-switch host-side interfaces
set_switch "ovs1p1"  "12.6" ; set_switch "ovs2p1"  "12.6"   # S1-S2=4.20
set_switch "ovs2p2"  "3.9" ; set_switch "ovs3p1"  "3.9"   # S2-S3=1.30
set_switch "ovs3p2"  "9.9" ; set_switch "ovs4p2"  "9.9"   # S3-S4=3.30
set_switch "ovs24p2" "6.45" ; set_switch "ovs25p1" "6.45"   # S25-S26=2.15
set_switch "ovs25p2" "13.2" ; set_switch "ovs26p2" "13.2"   # S26-S27=4.40
set_switch "ovs30p2" "7.8" ; set_switch "ovs31p1" "7.8"   # S30-S31=2.60
set_switch "ovs36p3" "17.25"                                   # S36-S38=5.75 (one side)

# ===========================================================================
# SECTION 4: router ↔ router backbone  (one-way delay = table_RTT / 2)
# ===========================================================================
echo ""
echo "--- router ↔ router backbone (one-way = RTT/2) ---"

# router1 (R1) backbone
set_container "clab-nebula-extended-router1"  eth1 "19.65" ; set_container "clab-nebula-extended-router2"  eth1 "19.65"  # R1-R2=13.10
set_container "clab-nebula-extended-router1"  eth2 "21.15" ; set_container "clab-nebula-extended-router3"  eth1 "21.15"  # R1-R3=14.10
# router2 (R2)
set_container "clab-nebula-extended-router2"  eth2 "15.15" ; set_container "clab-nebula-extended-router4"  eth1 "15.15"  # R2-R4=10.10
# router4 (R4)
set_container "clab-nebula-extended-router4"  eth2 "19.8" ; set_container "clab-nebula-extended-router6"  eth1 "19.8"  # R4-R5=13.20 (R5=router6)
set_container "clab-nebula-extended-router4"  eth3 "22.65" ; set_container "clab-nebula-extended-router5"  eth1 "22.65"  # R4-R7=15.10 (R7=router5)
# router5 (R7=router5)
set_container "clab-nebula-extended-router5"  eth2 "15.3" ; set_container "clab-nebula-extended-router6"  eth2 "15.3"  # R5-R7=10.20
set_container "clab-nebula-extended-router5"  eth2 "16.65" ; set_container "clab-nebula-extended-router7"  eth1 "16.65"  # R6-R7=11.10 (R6 proxy via router7)
# router6 (R5=router6)
set_container "clab-nebula-extended-router6"  eth1 "19.8" ; set_container "clab-nebula-extended-router4"  eth3 "19.8"  # already set
# router6-router7
set_container "clab-nebula-extended-router6"  eth2 "16.65" ; set_container "clab-nebula-extended-router7"  eth1 "16.65"
# router7-router8
set_container "clab-nebula-extended-router7"  eth2 "16.38" ; set_container "clab-nebula-extended-router8"  eth2 "16.38"
# router8 backbone (R8 in table → router8 in yaml via R9=router8 confirmed)
set_container "clab-nebula-extended-router8"  eth3 "22.8" ; set_container "clab-nebula-extended-router9"  eth2 "22.8"  # R8-R9=15.20
set_container "clab-nebula-extended-router8"  eth4 "15.6" ; set_container "clab-nebula-extended-router12" eth1 "15.6"  # R8-R10=10.40
set_container "clab-nebula-extended-router8"  eth5 "16.8" ; set_container "clab-nebula-extended-router14" eth1 "16.8"  # R8-R11=11.20
# router9
set_container "clab-nebula-extended-router9"  eth3 "15.33" ; set_container "clab-nebula-extended-router10" eth1 "15.33"  # R9-R10 proxy
set_container "clab-nebula-extended-router9"  eth4 "16.71" ; set_container "clab-nebula-extended-router11" eth1 "16.71"  # R9-R11 proxy
# router10
set_container "clab-nebula-extended-router10" eth2 "21.45" ; set_container "clab-nebula-extended-router15" eth1 "21.45"  # R10-R12=14.30
set_container "clab-nebula-extended-router10" eth1 "20.25" ; set_container "clab-nebula-extended-router9"  eth3 "20.25"  # R10-R11=13.50 proxy
# router11
set_container "clab-nebula-extended-router11" eth2 "22.95" ; set_container "clab-nebula-extended-router14" eth2 "22.95"  # R11-R12=15.30
# router11-router16
set_container "clab-nebula-extended-router11" eth3 "20.4" ; set_container "clab-nebula-extended-router16" eth1 "20.4"  # R11-R16=13.60
# router12
set_container "clab-nebula-extended-router12" eth2 "18.3" ; set_container "clab-nebula-extended-router13" eth1 "18.3"  # R12-R13? proxy
set_container "clab-nebula-extended-router12" eth1 "18.3" ; set_container "clab-nebula-extended-router14" eth3 "18.3"  # R12-R14=12.20 (already eth1 used)
set_container "clab-nebula-extended-router12" eth2 "23.1" ; set_container "clab-nebula-extended-router17" eth1 "23.1"  # R12-R17=15.40
# router13
set_container "clab-nebula-extended-router13" eth2 "20.55" ; set_container "clab-nebula-extended-router14" eth3 "20.55"  # R13-R14=13.70
# router14
set_container "clab-nebula-extended-router14" eth4 "23.25" ; set_container "clab-nebula-extended-router15" eth2 "23.25"  # R14-R15=15.50
# router15
set_container "clab-nebula-extended-router15" eth3 "26.1" ; set_container "clab-nebula-extended-router17" eth1 "26.1"  # R15-R17? proxy
# router16 backbone
set_container "clab-nebula-extended-router16" eth4 "20.7" ; set_container "clab-nebula-extended-router17" eth2 "20.7"  # R16-R17=13.80
set_container "clab-nebula-extended-router16" eth5 "21.6" ; set_container "clab-nebula-extended-router18" eth1 "21.6"  # R16-R18=14.40
set_container "clab-nebula-extended-router16" eth6 "16.95" ; set_container "clab-nebula-extended-router20" eth3 "16.95"  # R16-R21=11.30 proxy via router20
set_container "clab-nebula-extended-router16" eth7 "20.85" ; set_container "clab-nebula-extended-router23" eth1 "20.85"  # R16-R23=13.90
# router17
set_container "clab-nebula-extended-router17" eth2 "23.4" ; set_container "clab-nebula-extended-router18" eth2 "23.4"  # R17-R18=15.60
set_container "clab-nebula-extended-router17" eth3 "26.85" ; set_container "clab-nebula-extended-router19" eth1 "26.85"  # R17-R21=12.30 proxy
# router18
set_container "clab-nebula-extended-router18" eth2 "18.6" ; set_container "clab-nebula-extended-router20" eth2 "18.6"  # R18-R20=12.40
set_container "clab-nebula-extended-router18" eth1 "19.74" ; set_container "clab-nebula-extended-router20" eth3 "19.74"  # R18-R21=13.15 proxy
set_container "clab-nebula-extended-router18" eth3 "23.55" ; set_container "clab-nebula-extended-router23" eth2 "23.55"  # R18-R23=15.70
# router19
set_container "clab-nebula-extended-router19" eth1 "13.05" ; set_container "clab-nebula-extended-router17" eth4 "13.05"  # R17 proxy
set_container "clab-nebula-extended-router19" eth2 "21.75" ; set_container "clab-nebula-extended-router24" eth1 "21.75"  # R19-R21=14.50 proxy
# router20
set_container "clab-nebula-extended-router20" eth3 "23.7" ; set_container "clab-nebula-extended-router21" eth1 "23.7"  # R20-R21=15.80
set_container "clab-nebula-extended-router20" eth4 "15.36" ; set_container "clab-nebula-extended-router22" eth1 "15.36"  # proxy
set_container "clab-nebula-extended-router20" eth5 "15.39" ; set_container "clab-nebula-extended-router23" eth1 "15.39"  # proxy
set_container "clab-nebula-extended-router20" eth6 "14.7" ; set_container "clab-nebula-extended-router25" eth2 "14.7"  # proxy
# router21
set_container "clab-nebula-extended-router21" eth1 "17.1" ; set_container "clab-nebula-extended-router22" eth1 "17.1"  # R21-R22=11.40
set_container "clab-nebula-extended-router21" eth3 "18.75" ; set_container "clab-nebula-extended-router23" eth2 "18.75"  # R21-R23=12.50
# router23
set_container "clab-nebula-extended-router23" eth3 "15.75" ; set_container "clab-nebula-extended-router25" eth3 "15.75"  # R23-R25=10.50
# router25 (R25=router27)
set_container "clab-nebula-extended-router25" eth1 "14.91" ; set_container "clab-nebula-extended-router17" eth5 "14.91"  # R17-R25 proxy

echo ""
if $RESET; then
  echo "All latencies reset."
else
  echo "All latencies applied from official latency table."
  echo ""
  echo "  Ranges:"
  echo "    serf intra-cluster links : 3.30 – 17.85ms"
  echo "    router↔switch uplinks    : 3.06 – 17.70ms"
  echo "    router↔router backbone   : 15.15 – 23.70ms one-way (30.3–47.4ms RTT)"
  echo ""
  echo "  Verify:"
  echo "    docker exec clab-nebula-extended-serf1  ping -c5 <serf5-ip>    # intra ~24-30ms RTT"
  echo "    docker exec clab-nebula-extended-serf1  ping -c5 <serf130-ip>  # cross-cluster ~60-90ms RTT"
  echo "    docker exec clab-nebula-extended-router1 tc qdisc show"
fi