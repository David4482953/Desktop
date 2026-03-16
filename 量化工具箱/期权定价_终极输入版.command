#!/bin/bash
clear
echo "====================================================="
echo "               期权定价大师 · 终极输入版"
echo "          支持：BS/二叉树/障碍/鲨鱼/希腊字母/绘图"
echo "====================================================="

python3 << 'PY_END'
# -*- coding: utf-8 -*-
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm

# ===================== 【你输入参数】 =====================
print("\n请输入期权基础数据：")
S = float(input("标的价格 S：") or 100)
K = float(input("行权价 K：") or 100)
T = float(input("到期时间（年）：") or 1)
r = float(input("无风险利率：") or 0.03)
sigma = float(input("波动率：") or 0.2)
H = float(input("障碍价格（敲出）：") or 115)

# ===================== BS 模型 =====================
def bs(S, K, T, r, sigma):
    d1 = (np.log(S/K) + (r + 0.5*sigma**2)*T) / (sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    call = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return call, delta, gamma, theta, vega

# ===================== 障碍期权 =====================
def barrier_up_out(S, K, T, r, sigma, H):
    C = bs(S, K, T, r, sigma)[0]
    lam = (r - 0.5*sigma**2)/sigma**2
    tmp = (H/S)**(2*lam)
    C2 = bs(H*H/S, K, T, r, sigma)[0]
    return C - tmp*C2

# ===================== 鲨鱼期权 =====================
def shark(S, K, T, r, sigma, H):
    return barrier_up_out(S, K, T, r, sigma, H)

# ===================== 计算 =====================
vanilla, d, g, t, v = bs(S, K, T, r, sigma)
barrier_val = barrier_up_out(S, K, T, r, sigma, H)
shark_val = shark(S, K, T, r, sigma, H)

# ===================== 输出 =====================
print("\n" + "="*60)
print("📊 期权定价结果")
print("="*60)
print(f"欧式期权价格：{vanilla:.4f}")
print(f"向上敲出障碍：{barrier_val:.4f}")
print(f"鲨鱼期权价格：{shark_val:.4f}")
print("\n📈 希腊字母")
print(f"Delta：{d:.4f}")
print(f"Gamma：{g:.4f}")
print(f"Theta：{t:.4f}")
print(f"Vega：{v:.4f}")
print("="*60)

# ===================== 画图 =====================
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

s_range = np.linspace(S*0.7, S*1.3, 100)
vanilla_pay = np.maximum(s_range - K, 0)
shark_pay = np.where(s_range >= H, 0, vanilla_pay)

plt.figure(figsize=(14,10))

plt.subplot(2,2,1)
plt.plot(s_range, vanilla_pay, lw=2, label="欧式收益")
plt.title("欧式期权收益")
plt.grid(True)

plt.subplot(2,2,2)
plt.plot(s_range, shark_pay, lw=2, c='r', label="鲨鱼收益")
plt.axvline(H, ls='--', c='k')
plt.title(f"鲨鱼期权（敲出{H}）")
plt.grid(True)

plt.subplot(2,2,3)
plt.plot(s_range, [bs(x,K,T,r,sigma)[1] for x in s_range], c='g')
plt.title("Delta 曲线")
plt.grid(True)

plt.subplot(2,2,4)
plt.plot(s_range, [bs(x,K,T,r,sigma)[2] for x in s_range], c='orange')
plt.title("Gamma 曲线")
plt.grid(True)

plt.tight_layout()
plt.show()
PY_END

echo -e "\n✅ 计算完成！"
read -p "按回车退出"
