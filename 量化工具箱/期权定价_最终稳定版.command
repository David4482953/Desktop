#!/bin/bash
clear
export PATH="/usr/local/bin:$PATH"
export PYTHONPATH="/Library/Python/3.9/site-packages:$PYTHONPATH"

python3 << 'PY_END'
# -*- coding: utf-8 -*-
import os
# 强制 Matplotlib 使用非交互式后端（Mac 核心修复）
import matplotlib
matplotlib.use('Agg')  # 先关闭图形显示，避免冲突
import matplotlib.pyplot as plt

import tkinter as tk
from tkinter import ttk, messagebox
import numpy as np
from scipy.stats import norm

# 全局设置中文
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.rcParams["axes.unicode_minus"] = False

# ================= 核心定价函数 =================
def bs_price(S, K, T, r, sigma):
    d1 = (np.log(S/K) + (r + 0.5*sigma**2)*T) / (sigma * np.sqrt(T))
    d2 = d1 - sigma * np.sqrt(T)
    call = S * norm.cdf(d1) - K * np.exp(-r*T) * norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1) / (S * sigma * np.sqrt(T))
    theta = (-S * norm.pdf(d1) * sigma / (2*np.sqrt(T)) - r * K * np.exp(-r*T) * norm.cdf(d2)) / 365
    vega = S * np.sqrt(T) * norm.pdf(d1) / 100
    return call, delta, gamma, theta, vega

def barrier_up_out(S, K, T, r, sigma, H):
    C = bs_price(S, K, T, r, sigma)[0]
    lam = (r - 0.5*sigma**2) / sigma**2
    factor = (H / S) ** (2 * lam)
    C2 = bs_price(H*H/S, K, T, r, sigma)[0]
    return C - factor * C2

# ================= 计算逻辑 =================
def calculate_and_plot():
    try:
        # 获取输入
        S = float(entry_S.get())
        K = float(entry_K.get())
        T = float(entry_T.get())
        r = float(entry_r.get())
        sigma = float(entry_sig.get())
        H = float(entry_H.get())

        # 计算
        vanilla, delta, gamma, theta, vega = bs_price(S, K, T, r, sigma)
        barrier_val = barrier_up_out(S, K, T, r, sigma, H)
        shark_val = barrier_val  # 鲨鱼期权即障碍敲出

        # 显示结果
        result_text = f"📊 最终定价结果\n"
        result_text += f"欧式期权价格：{vanilla:.4f}\n"
        result_text += f"障碍期权价格：{barrier_val:.4f}\n"
        result_text += f"鲨鱼期权价格：{shark_val:.4f}\n\n"
        result_text += f"📈 希腊字母\n"
        result_text += f"Delta：{delta:.4f}   Gamma：{gamma:.4f}\n"
        result_text += f"Theta：{theta:.4f}   Vega：{vega:.4f}"
        result_label.config(text=result_text)

        # 画图（先保存到内存，不直接显示，Mac 稳定）
        s_range = np.linspace(S*0.6, S*1.4, 200)
        vanilla_pay = np.maximum(s_range - K, 0)
        shark_pay = np.where(s_range >= H, 0, vanilla_pay)

        fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2, 2, figsize=(12, 8))

        ax1.plot(s_range, vanilla_pay, linewidth=2)
        ax1.set_title("欧式期权到期收益")
        ax1.grid(True)

        ax2.plot(s_range, shark_pay, linewidth=2, color='red')
        ax2.axvline(H, linestyle='--', color='black', label=f'障碍 {H}')
        ax2.set_title(f"鲨鱼期权（敲出 {H}）")
        ax2.legend()
        ax2.grid(True)

        ax3.plot(s_range, [bs_price(x, K, T, r, sigma)[1] for x in s_range], color='green')
        ax3.set_title("Delta 风险曲线")
        ax3.grid(True)

        ax4.plot(s_range, [bs_price(x, K, T, r, sigma)[2] for x in s_range], color='orange')
        ax4.set_title("Gamma 风险曲线")
        ax4.grid(True)

        plt.tight_layout()
        # 关键修复：保存图片到临时文件并打开，避免 Matplotlib 卡死
        temp_file = "/tmp/期权图表.png"
        plt.savefig(temp_file, dpi=150, bbox_inches='tight')
        plt.close(fig)  # 必须关闭，释放内存
        
        # 用系统预览打开图片
        os.system(f"open {temp_file}")

    except ValueError:
        messagebox.showerror("输入错误", "请输入有效的数字！")

# ================= 主窗口 =================
root = tk.Tk()
root.title("期权定价大师 · Mac 稳定版")
root.geometry("450x600")
root.resizable(False, False)  # 固定大小

# 输入框布局
frame_input = ttk.Frame(root)
frame_input.pack(pady=15, fill='x', padx=20)

ttk.Label(frame_input, text="标的价格 S：").grid(row=0, column=0, sticky='w', pady=5)
entry_S = ttk.Entry(frame_input); entry_S.insert(0, "100"); entry_S.grid(row=0, column=1, pady=5)

ttk.Label(frame_input, text="行权价 K：").grid(row=1, column=0, sticky='w', pady=5)
entry_K = ttk.Entry(frame_input); entry_K.insert(0, "100"); entry_K.grid(row=1, column=1, pady=5)

ttk.Label(frame_input, text="到期时间（年）：").grid(row=2, column=0, sticky='w', pady=5)
entry_T = ttk.Entry(frame_input); entry_T.insert(0, "1"); entry_T.grid(row=2, column=1, pady=5)

ttk.Label(frame_input, text="无风险利率：").grid(row=3, column=0, sticky='w', pady=5)
entry_r = ttk.Entry(frame_input); entry_r.insert(0, "0.03"); entry_r.grid(row=3, column=1, pady=5)

ttk.Label(frame_input, text="波动率：").grid(row=4, column=0, sticky='w', pady=5)
entry_sig = ttk.Entry(frame_input); entry_sig.insert(0, "0.2"); entry_sig.grid(row=4, column=1, pady=5)

ttk.Label(frame_input, text="障碍价格 H：").grid(row=5, column=0, sticky='w', pady=5)
entry_H = ttk.Entry(frame_input); entry_H.insert(0, "115"); entry_H.grid(row=5, column=1, pady=5)

# 计算按钮
calc_btn = ttk.Button(root, text="🧮 计算价格 + 生成图表", command=calculate_and_plot)
calc_btn.pack(pady=10)

# 结果显示
result_label = ttk.Label(root, text="请输入参数后点击计算", font=("Courier", 12), justify='left')
result_label.pack(pady=20)

root.mainloop()
PY_END
