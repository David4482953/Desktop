#!/bin/bash
clear
echo "====================================================="
echo "           期权定价大师 · 最终不闪退版"
echo "          支持：BS/障碍/鲨鱼/希腊字母/自动出图"
echo "====================================================="

python3 << 'PY_END'
# -*- coding: utf-8 -*-
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm
import os

# 强制后端，永不闪退
plt.switch_backend('Agg')
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

# ================= 输入参数（终端安全输入） =================
print("\n请输入期权参数：")
S = float(input("标的价格 S：") or 100)
K = float(input("行权价 K：") or 100)
T = float(input("到期时间（年）：") or 1)
r = float(input("无风险利率：") or 0.03)
sigma = float(input("波动率：") or 0.2)
H = float(input("障碍价格 H：") or 115)

# ================= BS 定价 =================
def bs(S, K, T, r, sigma):
    d1 = (np.log(S/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    call = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return call, delta, gamma, theta, vega

# ================= 障碍期权 =================
def barrier(S, K, T, r, sigma, H):
    C = bs(S, K, T, r, sigma)[0]
    lam = (r - 0.5*sigma**2)/sigma**2
    return C - (H/S)**(2*lam)*bs(H*H/S, K, T, r, sigma)[0]

# ================= 计算 =================
vanilla, d, g, t, v = bs(S, K, T, r, sigma)
bar_val = barrier(S, K, T, r, sigma, H)
shark_val = bar_val

# ================= 输出 =================
print("\n" + "="*60)
print("📊 期权定价结果")
print("="*60)
print(f"欧式期权：{vanilla:.4f}")
print(f"障碍期权：{bar_val:.4f}")
print(f"鲨鱼期权：{shark_val:.4f}")
print("\n📈 希腊字母")
print(f"Delta：{d:.4f}   Gamma：{g:.4f}")
print(f"Theta：{t:.4f}   Vega：{v:.4f}")
print("="*60)

# ================= 画图（自动保存+打开） =================
s_range = np.linspace(S*0.7, S*1.3, 100)
vanilla_pay = np.maximum(s_range - K, 0)
shark_pay = np.where(s_range >= H, 0, vanilla_pay)

fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2, 2, figsize=(12, 8))

ax1.plot(s_range, vanilla_pay, linewidth=2)
ax1.set_title("欧式期权收益")
ax1.grid(True)

ax2.plot(s_range, shark_pay, linewidth=2, color='red')
ax2.axvline(H, linestyle='--', color='black')
ax2.set_title(f"鲨鱼期权（敲出{H}）")
ax2.grid(True)

ax3.plot(s_range, [bs(x,K,T,r,sigma)[1] for x in s_range], color='green')
ax3.set_title("Delta 曲线")
ax3.grid(True)

ax4.plot(s_range, [bs(x,K,T,r,sigma)[2] for x in s_range], color='orange')
ax4.set_title("Gamma 曲线")
ax4.grid(True)

plt.tight_layout()
img_path = "/tmp/期权图表.png"
plt.savefig(img_path, dpi=150)
plt.close()

# 用系统预览打开图片（永不闪退）
os.system(f"open {img_path}")
print("✅ 图表已自动打开！")
PY_END

echo -e "\n🎉 计算完成！"
read -p "按回车退出"
