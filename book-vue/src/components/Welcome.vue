<template>
  <div class="welcome-container">
    <h1 class="welcome-title">欢迎使用图书管理系统</h1>
    <h2 class="welcome-subtitle">你好, {{ userName }}</h2>
    
    <div class="img-container">
      <img src="../assets/img/background.png" alt="Welcome Background"/>
    </div>
  </div>
</template>

<script>
export default {
  /* *** GEMINI 优化点 ***
    添加 computed 属性以获取用户名
  */
  computed: {
    userName() {
      // 尝试从 $root 获取用户名，如果失败则显示 '用户'
      if (this.$root && this.$root.$data && this.$root.$data.userStatus) {
        return this.$root.$data.userStatus.userName || '用户';
      }
      return '用户';
    }
  }
};
</script>

<style lang='less' scoped>
/* *** GEMINI 优化点 ***
  1. 添加了入场动画
  2. 美化了标题和图片样式
*/

/* 1. 定义入场动画 */
@keyframes welcome-fade-in {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* 2. 欢迎容器 */
.welcome-container {
  /* 应用动画 */
  animation: welcome-fade-in 0.7s ease-out;
  text-align: center;
  padding-top: 50px; /* 距离顶部留出空间 */
}

/* 3. 主标题 (应用 VI) */
.welcome-title {
  font-size: 32px;
  font-weight: 600;
  /* (关键) 应用“北理绿” */
  color: var(--color-school-bit-green, #3D9A4F);
  margin-bottom: 10px;
}

/* 4. 副标题 (个性化问候) */
.welcome-subtitle {
  font-size: 18px;
  font-weight: 400;
  color: #606266; /* Element UI 的常规文本颜色 */
  margin-bottom: 40px;
}

/* 5. 图片容器 */
.img-container {
  display: flex;
  justify-content: center;

  img {
    max-width: 600px; /* 设置一个最大宽度，防止图片过大 */
    width: 60%;
    border-radius: 8px; /* 给图片加个小圆角 */
    opacity: 0.85; /* 让图片柔和一点 */
  }
}
</style>