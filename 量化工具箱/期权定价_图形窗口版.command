#!/bin/bash
clear
python3 << 'PY_END'
# -*- coding: utf-8 -*-
import tkinter as tk
from tkinter import ttk, messagebox
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import norm
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]

# 定价函数
def bs(S,K,T,r,sigma):
    d1 = (np.log(S/K)+(r+0.5*sigma**2)*T)/(sigma*np.sqrt(T))
    d2 = d1-sigma*np.sqrt(T)
    call = S*norm.cdf(d1)-K*np.exp(-r*T)*norm.cdf(d2)
    delta = norm.cdf(d1)
    gamma = norm.pdf(d1)/(S*sigma*np.sqrt(T))
    theta = (-S*norm.pdf(d1)*sigma/(2*np.sqrt(T))-r*K*np.exp(-r*T)*norm.cdf(d2))/365
    vega = S*np.sqrt(T)*norm.pdf(d1)/100
    return call,delta,gamma,theta,vega

def barrier(S,K,T,r,sigma,H):
    c=bs(S,K,T,r,sigma)[0]
    lam=(r-0.5*sigma**2)/sigma**2
    return c - (H/S)**(2*lam)*bs(H*H/S,K,T,r,sigma)[0]

# 计算按钮
def calc():
    try:
        S=float(entry_S.get())
        K=float(entry_K.get())
        T=float(entry_T.get())
        r=float(entry_r.get())
        sig=float(entry_sig.get())
        H=float(entry_H.get())
        
        call,d,g,t,v=bs(S,K,T,r,sig)
        bar=barrier(S,K,T,r,sig,H)
        
        res=f"✅ 欧式期权：{call:.4f}\n"
        res+=f"✅ 障碍期权：{bar:.4f}\n"
        res+=f"✅ 鲨鱼期权：{bar:.4f}\n\n"
        res+=f"Delta：{d:.4f}\nGamma：{g:.4f}\nTheta：{t:.4f}\nVega：{v:.4f}"
        result_text.set(res)

        s_range=np.linspace(S*0.7,S*1.3,100)
        v_pay=np.maximum(s_range-K,0)
        s_pay=np.where(s_range>=H,0,v_pay)
        
        plt.figure(figsize=(12,8))
        plt.subplot(221);plt.plot(s_range,v_pay);plt.title("欧式收益")
        plt.subplot(222);plt.plot(s_range,s_pay);plt.axvline(H,ls='--');plt.title("鲨鱼期权")
        plt.subplot(223);plt.plot(s_range,[bs(x,K,T,r,sig)[1] for x in s_range]);plt.title("Delta")
        plt.subplot(224);plt.plot(s_range,[bs(x,K,T,r,sig)[2] for x in s_range]);plt.title("Gamma")
        plt.tight_layout()
        plt.show()
    except:
        messagebox.showerror("错误","请输入正确数字")

# 窗口
root=tk.Tk()
root.title("期权定价大师 · 图形窗口版")
root.geometry("420x550")

result_text=tk.StringVar()

ttk.Label(root,text="标的价格 S：").pack()
entry_S=ttk.Entry(root);entry_S.insert(0,"100");entry_S.pack()

ttk.Label(root,text="行权价 K：").pack()
entry_K=ttk.Entry(root);entry_K.insert(0,"100");entry_K.pack()

ttk.Label(root,text="到期时间（年）：").pack()
entry_T=ttk.Entry(root);entry_T.insert(0,"1");entry_T.pack()

ttk.Label(root,text="无风险利率：").pack()
entry_r=ttk.Entry(root);entry_r.insert(0,"0.03");entry_r.pack()

ttk.Label(root,text="波动率：").pack()
entry_sig=ttk.Entry(root);entry_sig.insert(0,"0.2");entry_sig.pack()

ttk.Label(root,text="障碍价格 H：").pack()
entry_H=ttk.Entry(root);entry_H.insert(0,"115");entry_H.pack()

ttk.Button(root,text="🧮 计算价格 + 画图",command=calc).pack(pady=10)
ttk.Label(root,textvariable=result_text,font=("Courier",12)).pack()

root.mainloop()
PY_END
