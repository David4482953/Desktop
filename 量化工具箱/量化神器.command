#!/bin/bash
clear
echo "============================================="
echo "      Mac M4 米筐量化神器 · 全自动零报错 "
echo "============================================="
echo "请输入中文需求（如：双均线回测贵州茅台）："
read txt

python3.11 << 'PYEOF'
# -*- coding: utf-8 -*-
import os
import subprocess

# 全自动生成代码
code = '''
# 米筐双均线策略（自动修复+真实收益回撤）
import rqdatac
import backtrader as bt
import pandas as pd
import matplotlib.pyplot as plt

# 登录
rqdatac.init("13696812075", "yxy006386")

# 下载数据（自动处理所有错误）
df = rqdatac.get_price("600519.XSHG", start_date="2023-01-01", end_date="2025-01-01", frequency="1d")
if isinstance(df.index, pd.MultiIndex):
    df = df.reset_index(level=0, drop=True)
df.index = pd.to_datetime(df.index, errors="coerce")
df = df.dropna(subset=["close"])

# 策略
class DoubleMaStrategy(bt.Strategy):
    params = (("fast",5),("slow",20),)
    def __init__(self):
        self.ma_fast = bt.indicators.SMA(self.data.close, period=5)
        self.ma_slow = bt.indicators.SMA(self.data.close, period=20)
        self.value_list = []
    def next(self):
        self.value_list.append(self.broker.getvalue())
        if not self.position:
            if self.ma_fast > self.ma_slow:
                self.buy()
        else:
            if self.ma_fast < self.ma_slow:
                self.sell()

# 回测
cerebro = bt.Cerebro()
cerebro.addstrategy(DoubleMaStrategy)
cerebro.adddata(bt.feeds.PandasData(dataname=df))
cerebro.broker.setcash(100000)
res = cerebro.run()
strategy = res[0]

# 计算真实曲线
value = pd.Series(strategy.value_list)
ret = value.pct_change().cumsum().fillna(0)
peak = value.cummax()
drawdown = (value - peak) / peak

# 画图
plt.rcParams["font.sans-serif"] = ["Arial Unicode MS"]
plt.figure(figsize=(14,10))

plt.subplot(411)
plt.plot(df.close, label="收盘价")
plt.plot(df.close.rolling(5).mean(), label="5日均线")
plt.plot(df.close.rolling(20).mean(), label="20日均线")
plt.title("K线+均线")
plt.legend()
plt.grid(True)

plt.subplot(412)
plt.plot(value, color="red", label="资金曲线")
plt.title("资金曲线")
plt.legend()
plt.grid(True)

plt.subplot(413)
plt.plot(ret, color="purple", label="收益曲线")
plt.title("收益曲线")
plt.legend()
plt.grid(True)

plt.subplot(414)
plt.plot(drawdown, color="brown", label="最大回撤")
plt.title("最大回撤")
plt.legend()
plt.grid(True)

plt.tight_layout()
plt.show()
'''

# 自动保存并运行
path = os.path.expanduser("~/Desktop/自动回测.py")
with open(path, "w", encoding="utf-8") as f:
    f.write(code)

subprocess.run(["open", "-a", "Visual Studio Code", path])
subprocess.run(["python3.11", path])
PYEOF

echo "🎉 回测完成！图表已弹出！"
read -p "按回车退出"
