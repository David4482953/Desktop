#!/bin/bash
clear
echo "====================================================="
echo "           期权定价 · 纯计算版（无图稳定）"
echo "          输入参数 → 出价格 → 出希腊字母"
echo "====================================================="

python3 -u << 'PY_END'
# -*- coding: utf-8 -*-
import numpy as np
from scipy.stats import norm

# ===================== 输入参数 =====================
print("\n请输入期权参数：")
S = float(input("标的价格 S：") or 100)
K = float(input("行权价 K：") or 100)
T = float(input("到期时间（年）：") or 1)
r = float(input("无风险利率：") or 0.03)
sigma = float(input("波动率：") or 0.2)
H = float(input("障碍价格 H：") or 115)

# ===================== BS 定价 =====================
def bs(S, K, T, r, sigma):
    d1 = (np.log(S/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    call = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return call, delta, gamma, theta, vega

# ===================== 障碍期权 =====================
def barrier(S, K, T, r, sigma, H):
    C = bs(S, K, T, r, sigma)[0]
    lam = (r - 0.5*sigma**2)/sigma**2
    return C - (H/S)**(2*lam)*bs(H*H/S, K, T, r, sigma)[0]

# ===================== 计算 =====================
vanilla, d, g, t, v = bs(S, K, T, r, sigma)
bar_val = barrier(S, K, T, r, sigma, H)
shark_val = bar_val

# ===================== 输出结果 =====================
print("\n" + "="*60)
print("📊 期权定价结果")
print("="*60)
print(f"欧式期权价格：{vanilla:.4f}")
print(f"障碍期权价格：{bar_val:.4f}")
print(f"鲨鱼期权价格：{shark_val:.4f}")
print("\n📈 希腊字母")
print(f"Delta：{d:.4f}")
print(f"Gamma：{g:.4f}")
print(f"Theta：{t:.4f}")
print(f"Vega：{v:.4f}")
print("="*60)
print("✅ 计算完成！")
PY_END

echo ""
read -p "按回车退出"
