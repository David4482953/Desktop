#!/bin/bash
clear
cd "$(dirname "$0")"
python3 -x "$0"
exit
# -*- coding: utf-8 -*-
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm

# ===================== 固定参数 =====================
S0 = 100
K = 100
T = 1
r = 0.03
sigma = 0.2
H = 115  # 障碍价格
L = 90   # 下方障碍

# ===================== 1. 标准BS =====================
def bs(S, K, T, r, sigma):
    d1 = (np.log(S/K) + (r + 0.5*sigma**2)*T) / (sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    price = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return price, delta, gamma, theta, vega

# ===================== 2. 障碍期权（敲出） =====================
def barrier_down_out(S0, K, T, r, sigma, L):
    price_bs = bs(S0, K, T, r, sigma)[0]
    factor = (L/S0)**(2*(r - 0.5*sigma**2)/sigma**2 - 1)
    return price_bs - factor * bs(L**2/S0, K, T, r, sigma)[0]

def barrier_up_out(S0, K, T, r, sigma, H):
    price_bs = bs(S0, K, T, r, sigma)[0]
    factor = (H/S0)**(2*(r - 0.5*sigma**2)/sigma**2 - 1)
    return price_bs - factor * bs(H**2/S0, K, T, r, sigma)[0]

# ===================== 3. 鲨鱼期权（经典结构） =====================
def shark(S0, K, T, r, sigma, H):
    p1 = bs(S0, K, T, r, sigma)[0]
    p2 = barrier_up_out(S0, K, T, r, sigma, H)
    return p2

# ===================== 4. 二元期权 =====================
def binary(S0, K, T, r, sigma):
    d1 = (np.log(S0/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    return np.exp(-r*T) * norm.cdf(d2)

# ===================== 5. 计算 =====================
vanilla, d, g, t, v = bs(S0, K, T, r, sigma)
up_out = barrier_up_out(S0, K, T, r, sigma, H)
down_out = barrier_down_out(S0, K, T, r, sigma, L)
shark_price = shark(S0, K, T, r, sigma, H)
bin_price = binary(S0, K, T, r, sigma)

# ===================== 输出 =====================
print("="*70)
print("📊 期权定价大师 · 完整版（支持复杂期权）✅")
print("="*70)
print(f"标的：{S0} | 行权：{K} | 到期：{T}年 | 障碍上：{H} | 障碍下：{L}")
print("="*70)
print(f"🔹 欧式期权：{vanilla:.4f}")
print(f"🔹 向上敲出障碍：{up_out:.4f}")
print(f"🔹 向下敲出障碍：{down_out:.4f}")
print(f"🔹 鲨鱼期权：{shark_price:.4f}")
print(f"🔹 二元期权：{bin_price:.4f}")
print("="*70)
print("📈 希腊字母（欧式）")
print(f"Delta：{d:.4f}   Gamma：{g:.4f}")
print(f"Theta：{t:.4f}   Vega：{v:.4f}")
print("="*70)
print("✅ 计算完成！")

# ===================== 画图 =====================
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False
s_range = np.linspace(S0*0.7, S0*1.3, 100)

payoff_vanilla = np.maximum(s_range - K, 0)
payoff_shark = np.maximum(s_range - K, 0) * (s_range < H)

plt.figure(figsize=(13,8))

plt.subplot(2,2,1)
plt.plot(s_range, payoff_vanilla, lw=2, label="欧式收益")
plt.title("欧式期权收益")
plt.grid(True)

plt.subplot(2,2,2)
plt.plot(s_range, payoff_shark, lw=2, color="red", label="鲨鱼期权收益")
plt.axvline(H, color="black", linestyle="--", label=f"障碍{H}")
plt.title("鲨鱼期权（敲出结构）")
plt.legend()
plt.grid(True)

plt.subplot(2,2,3)
plt.plot(s_range, [bs(x,K,T,r,sigma)[1] for x in s_range], color="green")
plt.title("Delta 曲线")
plt.grid(True)

plt.subplot(2,2,4)
plt.plot(s_range, [bs(x,K,T,r,sigma)[2] for x in s_range], color="orange")
plt.title("Gamma 曲线")
plt.grid(True)

plt.tight_layout()
plt.show()
