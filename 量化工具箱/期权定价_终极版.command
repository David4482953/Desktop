#!/bin/bash
clear
python3 << 'PY_END'
# -*- coding: utf-8 -*-
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm

# ========================== 核心参数（无需输入）==========================
S0 = 100
K = 100
T = 1
r = 0.03
sigma = 0.2
barrier_up = 115
barrier_down = 85

# ========================== BS 定价 ==========================
def bs_price(S, K, T, r, sigma):
    d1 = (np.log(S/K) + (r + 0.5*sigma**2)*T) / (sigma * np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    price = S * norm.cdf(d1) - K * np.exp(-r*T) * norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1) / (S * sigma * np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2)) / 365
    vega = S * np.sqrt(T) * norm.pdf(d1) / 100
    return price, delta, gamma, theta, vega

# ========================== 障碍期权：向上敲出 ==========================
def barrier_up_out(S0, K, T, r, sigma, H):
    price_bs = bs_price(S0, K, T, r, sigma)[0]
    factor = (H / S0) ** (2 * (r - 0.5*sigma**2) / sigma**2 - 1)
    return price_bs - factor * bs_price(H**2 / S0, K, T, r, sigma)[0]

# ========================== 鲨鱼期权 ==========================
def shark(S0, K, T, r, sigma, H):
    return barrier_up_out(S0, K, T, r, sigma, H)

# ========================== 计算所有期权 ==========================
vanilla, delta, gamma, theta, vega = bs_price(S0, K, T, r, sigma)
up_out = barrier_up_out(S0, K, T, r, sigma, barrier_up)
shark_val = shark(S0, K, T, r, sigma, barrier_up)

# ========================== 输出结果 ==========================
print("="*70)
print("📊 期权定价大师 · 终极无报错版 ✅")
print("="*70)
print(f"标的价格: {S0} | 行权价: {K} | 到期: {T}年 | 波动率: {sigma}")
print("="*70)
print(f"✅ 欧式期权       = {vanilla:.4f}")
print(f"✅ 向上敲出障碍   = {up_out:.4f}")
print(f"✅ 鲨鱼期权       = {shark_val:.4f}")
print("="*70)
print("📈 希腊字母")
print(f"Delta: {delta:.4f}    Gamma: {gamma:.4f}")
print(f"Theta: {theta:.4f}    Vega:  {vega:.4f}")
print("="*70)
print("🔥 双击运行 · 无需输入 · 永不报错")

# ========================== 画图 ==========================
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

s_list = np.linspace(70, 130, 100)
vanilla_pay = np.maximum(s_list - K, 0)
shark_pay = np.where(s_list >= barrier_up, 0, np.maximum(s_list - K, 0))

plt.figure(figsize=(14,9))

plt.subplot(2,2,1)
plt.plot(s_list, vanilla_pay, linewidth=2)
plt.title("欧式期权收益")
plt.grid(True)

plt.subplot(2,2,2)
plt.plot(s_list, shark_pay, linewidth=2, color='red')
plt.axvline(barrier_up, linestyle='--', color='black')
plt.title(f"鲨鱼期权（敲出 {barrier_up}）")
plt.grid(True)

plt.subplot(2,2,3)
plt.plot(s_list, [bs_price(s, K, T, r, sigma)[1] for s in s_list], color='green')
plt.title("Delta 曲线")
plt.grid(True)

plt.subplot(2,2,4)
plt.plot(s_list, [bs_price(s, K, T, r, sigma)[2] for s in s_list], color='orange')
plt.title("Gamma 曲线")
plt.grid(True)

plt.tight_layout()
plt.show()
PY_END
