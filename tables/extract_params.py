import re
import sys

if len(sys.argv) < 2:
    sys.exit(1)

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    text = f.read()

clk_period = re.search(r"([\d\.]+?)(?<!\s0\.00)\s*clock core_clock \(rise edge\)", text, re.M | re.S).group(1)
worst_sslack = re.search(r"worst slack ([\d\.\-]+?)$", text, re.M | re.S).group(1)
worst_hslack = re.search(r"report_checks -path_delay min.+?([\d\.\-]+?)\s*?slack", text, re.M | re.S).group(1)
power = re.search(r"finish report_power.+?([\d\.\-e]+) 100\.0%", text, re.M | re.S).group(1)
area = re.search(r"Design area ([\d\.]+?)\s", text, re.M | re.S).group(1)
print(f"{clk_period},{worst_sslack},{worst_hslack},{power},{area}")
