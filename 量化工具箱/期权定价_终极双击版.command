#!/bin/bash
clear
python3 << 'PY_END'
# -*- coding: utf-8 -*-
# =====================【你只改这里！所有参数在这里！】=====================
S       = 100    # 标的价格
K       = 100    # 行权价
T       = 1.0    # 到期时间（年）
r       = 0.03   # 无风险利率
sigma   = 0.2    # 波动率
barrier = 115    # 障碍价（敲出）
# =========================================================================

import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm
import os

plt.switch_backend('Agg')
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

# 定价函数
def bs(S, K, T, r, sigma):
    d1 = (np.log(S/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    call = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return call, delta, gamma, theta, vega

def barrier_price(S, K, T, r, sigma, H):
    C = bs(S, K, T, r, sigma)[0]
    lam = (r - 0.5*sigma**2)/sigma**2
    return C - (H/S)**(2*lam)*bs(H*H/S, K, T, r, sigma)[0]

# 计算
vanilla, d, g, t, v = bs(S, K, T, r, sigma)
bar_val = barrier_price(S, K, T, r, sigma, barrier)
shark_val = bar_val

# 输出结果
print("="*60)
print("📊 期权定价结果（双击直接算）")
print("="*60)
print(f"标的价格：{S}")
print(f"行权价：{K}")
print(f"到期时间：{T}年")
print(f"波动率：{sigma}")
print(f"障碍价：{barrier}")
print("="*60)
print(f"✅ 欧式期权：{vanilla:.4f}")
print(f"✅ 障碍期权：{bar_val:.4f}")
print(f"✅ 鲨鱼期权：{shark_val:.4f}")
print("\n📈 希腊字母")
print(f"Delta：{d:.4f}")
print(f"Gamma：{g:.4f}")
print(f"Theta：{t:.4f}")
print(f"Vega：{v:.4f}")
print("="*60)

# 画图
s_range = np.linspace(S*0.7, S*1.3, 100)
vanilla_pay = np.maximum(s_range - K, 0)
shark_pay = np.where(s_range >= barrier, 0, vanilla_pay)

fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2,2, figsize=(12,8))
ax1.plot(s_range, vanilla_pay, lw=2); ax1.set_title("欧式收益"); ax1.grid(True)
ax2.plot(s_range, shark_pay, lw=2, c='r'); ax2.axvline(barrier, ls='--', c='k'); ax2.set_title("鲨鱼期权"); ax2.grid(True)
ax3.plot(s_range, [bs(x,K,T,r,sigma)[1] for x in s_range], c='g'); ax3.set_title("Delta"); ax3.grid(True)
ax4.plot(s_range, [bs(x,K,T,r,sigma)[2] for x in s_range], c='orange'); ax4.set_title("Gamma"); ax4.grid(True)

plt.tight_layout()
img_path = "/tmp/options.png"
plt.savefig(img_path, dpi=150)
plt.close()
os.system(f"open {img_path}")
print("✅ 图表已打开！")
PY_END
read -p "按回车退出"
