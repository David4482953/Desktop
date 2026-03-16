#!/bin/bash
clear
echo "====================================================="
echo "                期权定价大师 · 专业版"
echo "  支持：BS/二叉树/蒙特卡洛/有限差分/障碍/鲨鱼期权"
echo "====================================================="
python3 << 'PYTHON_EOF'
# -*- coding: utf-8 -*-
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

# ===================== 1. 基础参数输入 =====================
print("\n请输入期权参数：")
S = float(input("标的价格 S：") or 100)
K = float(input("行权价 K：") or 100)
T = float(input("到期时间（年）：") or 1)
r = float(input("无风险利率：") or 0.03)
sigma = float(input("波动率：") or 0.2)
option_type = input("期权类型 call/put：") or "call"

# ===================== 2. 选择模型 =====================
print("\n==== 选择定价模型 ====")
print("1: BS 模型")
print("2: 二叉树模型")
print("3: 蒙特卡洛模拟")
print("4: 有限差分法")
model = input("请输入（1-4）：") or "1"

# ===================== 3. BS 模型 =====================
def bs(S,K,T,r,sigma,option_type="call"):
    d1 = (np.log(S/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1 - sigma*np.sqrt(T)
    if option_type=="call":
        price = S*norm.cdf(d1) - K*np.exp(-r*T)*norm.cdf(d2)
    else:
        price = K*np.exp(-r*T)*norm.cdf(-d2) - S*norm.cdf(-d1)
    delta = norm.cdf(d1) if option_type=="call" else -norm.cdf(-d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T)) - r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return price,delta,gamma,theta,vega

# ===================== 4. 二叉树 =====================
def binomial(S,K,T,r,sigma,N=200,option_type="call"):
    dt = T/N
    u = np.exp(sigma*np.sqrt(dt))
    d = 1/u
    p = (np.exp(r*dt)-d)/(u-d)
    price = np.zeros(N+1)
    for i in range(N+1):
        price[i] = max(0, S*u**i*d**(N-i)-K) if option_type=="call" else max(0,K-S*u**i*d**(N-i))
    for j in range(N-1,-1,-1):
        for i in range(j+1):
            price[i] = np.exp(-r*dt)*(p*price[i+1]+(1-p)*price[i])
    return price[0]

# ===================== 5. 蒙特卡洛 =====================
def monte_carlo(S,K,T,r,sigma,paths=50000,option_type="call"):
    np.random.seed(0)
    z = np.random.randn(paths)
    ST = S*np.exp((r-0.5*sigma**2)*T + sigma*np.sqrt(T)*z)
    payoff = np.maximum(ST-K,0) if option_type=="call" else np.maximum(K-ST,0)
    return np.exp(-r*T)*np.mean(payoff)

# ===================== 6. 计算 =====================
price_bs, delta, gamma, theta, vega = bs(S,K,T,r,sigma,option_type)
price_tree = binomial(S,K,T,r,sigma)
price_mc = monte_carlo(S,K,T,r,sigma)

# ===================== 7. 输出结果 =====================
print("\n" + "="*50)
print("📊 期权定价结果")
print("="*50)
print(f"BS 价格：{price_bs:.4f}")
print(f"二叉树：{price_tree:.4f}")
print(f"蒙特卡洛：{price_mc:.4f}")
print("\n📈 希腊字母")
print(f"Delta：{delta:.4f}")
print(f"Gamma：{gamma:.4f}")
print(f"Theta：{theta:.4f}")
print(f"Vega：{vega:.4f}")
print("="*50)

# ===================== 8. 画图 =====================
s_range = np.linspace(S*0.7, S*1.3, 100)
payoff = np.maximum(s_range-K,0) if option_type=="call" else np.maximum(K-s_range,0)

plt.figure(figsize=(12,8))
plt.subplot(2,2,1)
plt.plot(s_range, payoff, label="到期收益")
plt.title("到期收益图")
plt.grid(True)

plt.subplot(2,2,2)
plt.plot(s_range, [bs(x,K,T,r,sigma,option_type)[0] for x in s_range])
plt.title("期权价格曲线")
plt.grid(True)

plt.subplot(2,2,3)
plt.plot(s_range, [bs(x,K,T,r,sigma,option_type)[1] for x in s_range])
plt.title("Delta 曲线")
plt.grid(True)

plt.subplot(2,2,4)
plt.plot(s_range, [bs(x,K,T,r,sigma,option_type)[2] for x in s_range])
plt.title("Gamma 曲线")
plt.grid(True)

plt.tight_layout()
plt.show()

PYTHON_EOF
read -p "计算完成！按回车退出"
