package com.jiebujie.app

import android.app.Application
import androidx.fragment.app.strictmode.FragmentStrictMode

class MyApplication : Application() {
  override fun onCreate() {
    super.onCreate()

    // 在全局 App 启动时，彻底将 Fragment 严格模式的惩罚机制改为“只打日志，不闪退”
    // 这样整个 App 里的所有第三方 SDK Activity 都会生效
    FragmentStrictMode.defaultPolicy = FragmentStrictMode.Policy.Builder()
        .penaltyLog()
        .build()
  }
}