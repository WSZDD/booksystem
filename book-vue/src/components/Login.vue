<template>
  <div class="login_container">
    
    <ul class="bg-bubbles">
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
      <li></li>
    </ul>

    <div class="login_box">
      <div class="avatar_box">
        <img src="../assets/img/logo.png" alt=""/>
      </div>
      <div id="title">图书管理系统</div>
      <el-form :model="loginForm" :rules="rules" ref="loginFormRef" label-width="0px" class="login_form">
        <el-form-item prop="username">
          <el-input v-model="loginForm.username" prefix-icon="iconfont icon-yonghu" placeholder="用户名"></el-input>
        </el-form-item>
        <el-form-item prop="password">
          <el-input v-model="loginForm.password" prefix-icon="iconfont icon-suo" type="password" placeholder="密码"></el-input>
        </el-form-item>
        <el-form-item class="btns">
          <el-button type="primary" @click="submitForm">登 录</el-button>
          <el-button type="info" @click="resetForm">重 置</el-button>
        </el-form-item>
      </el-form>
    </div>
  </div>
</template>

<script>
/* * ------------------------------------------------
 * 1. 【新增】鼠标互动 JS
 * ------------------------------------------------
 */
export default {
  data() {
    return {
      loginForm: {
        username: "admin",
        password: "123456",
      },
      rules: {
        username: [
          {required: true, message: "请输入用户名", trigger: "blur"},
          {min: 3, max: 10, message: "长度在3到10个字符", trigger: "blur"}
        ],
        password: [
          {required: true, message: "请输入密码", trigger: "blur"},
          {min: 6, max: 16, message: "长度在6到16个字符", trigger: "blur"}
        ],
      },
      
      /* --- 【新增 v6】 --- */
      mouseX: 0,
      mouseY: 0,
      bubbles: [],
      animationFrameId: null,
      /* --- 【新增 v6 结束】 --- */
    };
  },

  /* --- 【新增 v6】 --- */
  mounted() {
    // 1. 获取所有气泡元素
    this.bubbles = this.$el.querySelectorAll('.bg-bubbles li');
    
    // 2. 监听鼠标移动
    window.addEventListener('mousemove', this.handleMouseMove);
    
    // 3. 启动动画循环
    this.updateBubbles();
  },

  beforeDestroy() {
    // 4. 组件销毁时清除监听和动画
    window.removeEventListener('mousemove', this.handleMouseMove);
    cancelAnimationFrame(this.animationFrameId);
  },
  /* --- 【新增 v6 结束】 --- */

  methods: {
    // 提交登录请求 (v5 不变)
    submitForm() {
      this.$refs.loginFormRef.validate(async (valid) => {
        if (!valid) return false;
        const {data: res} = await this.$http.post("/book/user/login", this.loginForm);
        if (res.code !== 200) return this.$message.error(res.msg);
        this.$message.success(res.msg);
        this.$root.$data.userStatus = res.data;
        this.$root.updatePriv();
        await this.$router.push("/home");
      });
    },

    // 重置表单 (v5 不变)
    resetForm() {
      this.$refs.loginFormRef.resetFields();
    },

    /* --- 【新增 v6】 --- */
    
    // 1. 实时更新鼠标位置
    handleMouseMove(e) {
      this.mouseX = e.clientX;
      this.mouseY = e.clientY;
    },

    // 2. 动画循环 (核心)
    updateBubbles() {
      const repelRadius = 150; // 鼠标排斥范围
      const repelStrength = 50; // 排斥力量

      this.bubbles.forEach(bubble => {
        const rect = bubble.getBoundingClientRect();
        // 获取气泡中心点
        const bubbleX = rect.left + rect.width / 2;
        const bubbleY = rect.top + rect.height / 2;

        const dx = bubbleX - this.mouseX;
        const dy = bubbleY - this.mouseY;
        const distance = Math.sqrt(dx * dx + dy * dy);

        if (distance < repelRadius) {
          // 鼠标在范围内
          const force = (repelRadius - distance) / repelRadius; // 0-1 的力
          const pushX = (dx / distance) * force * repelStrength;
          const pushY = (dy / distance) * force * repelStrength;

          bubble.style.transform = `translate(${pushX}px, ${pushY}px)`;
          bubble.style.transition = 'transform 0.1s ease-out'; // 快速反应
        } else {
          // 鼠标在范围外
          bubble.style.transform = 'translate(0, 0)';
          bubble.style.transition = 'transform 0.7s ease-in-out'; // 缓慢归位
        }
      });

      // 持续循环
      this.animationFrameId = requestAnimationFrame(this.updateBubbles);
    }
    /* --- 【新增 v6 结束】 --- */
  },
};
</script>

<style lang="less" scoped>
/* * ------------------------------------------------
 * 1. CSS 动画定义 (Keyframes)
 * ------------------------------------------------
 */

/* 1.1 (保留) 登录框入场动画 */
@keyframes fade-in-down {
  from { opacity: 0; transform: translateY(30px); }
  to { opacity: 1; transform: translateY(0); }
}

/* 1.2 (保留) Logo 入场动画 */
@keyframes scale-in {
  from { opacity: 0; transform: translateX(-50%) scale(0.7); }
  to { opacity: 1; transform: translateX(-50%) scale(1); }
}

/* 1.3 【v6 修改】气泡动画 (控制 bottom, 释放 transform) */
@keyframes bubble-up {
  0% {
    /* (关键) 动画从底部开始 */
    bottom: -160px; 
    opacity: 0;
  }
  50% {
    opacity: 0.7; /* 出现 */
  }
  100% {
    /* (关键) 动画到顶部结束 */
    bottom: 110vh; 
    opacity: 0;
  }
}

/* * ------------------------------------------------
 * 2. 容器：(v5 不变)
 * ------------------------------------------------
 */
.login_container {
  background-image: linear-gradient(135deg, 
    var(--color-school-dark-green, #005B30), 
    #004122
  );
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  overflow: hidden; 
  position: relative;
}

/* * ------------------------------------------------
 * 3. 登录框：(v5 不变)
 * ------------------------------------------------
 */
.login_box {
  width: 400px;
  height: auto; 
  background-color: #ffff;
  border-radius: 8px; 
  box-shadow: 0 4px 25px rgba(0, 0, 0, 0.1);
  position: relative; 
  z-index: 2; /* 在气泡之上 */
  padding: 100px 40px 40px 40px; 
  box-sizing: border-box;
  animation: fade-in-down 0.6s ease-out; /* (保留) 入场动画 */
}

/* * ------------------------------------------------
 * 4. Logo：(v5 不变)
 * ------------------------------------------------
 */
.avatar_box {
  position: absolute;
  left: 50%;
  top: -75px; 
  width: 150px; 
  height: 150px;
  border: 6px solid var(--color-school-bit-green, #3D9A4F);
  border-radius: 50%;
  padding: 6px; 
  box-sizing: border-box;
  background-color: #fff; 
  box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1); 
  transform: translateX(-50%);
  animation: scale-in 0.6s ease-out 0.2s; /* (保留) 入场动画 */
  animation-fill-mode: backwards; 
  transition: transform 0.3s ease, box-shadow 0.3s ease;
  z-index: 3; /* 确保 Logo 在最顶层 */

  img {
    width: 100%;
    height: 100%;
    border-radius: 50%;
    background-color: #eeee; 
  }

  &:hover {
    transform: translateX(-50%) translateY(-5px) scale(1.05);
    box-shadow: 0 8px 15px rgba(0, 0, 0, 0.15);
  }
}

/* * ------------------------------------------------
 * 5. 标题和表单 (v5 不变)
 * ------------------------------------------------
 */
#title { /* ... 样式不变 ... */
  text-align: center; font-size: 26px; font-weight: 600;
  color: #303133; margin-top: 0; margin-bottom: 25px;
}
.login_form { width: 100%; }
.btns {
  .el-button--primary { width: 100%; }
  .el-button--info { width: 100%; margin-left: 0; margin-top: 10px; }
}


/* * ------------------------------------------------
 * 6. 【v6 修改】动态气泡样式
 * ------------------------------------------------
 */
.bg-bubbles {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  z-index: 1; /* 在背景之上，在登录框之下 */
}

.bg-bubbles li {
  position: absolute;
  list-style: none;
  display: block;
  
  /* (关键) 动画控制 bottom, transform 留给 JS */
  bottom: -160px; 
  
  background: rgba(255, 255, 255, 0.15);
  box-shadow: 0 0 10px rgba(255, 255, 255, 0.3);
  border-radius: 50%;
  
  /* (关键) 应用上升动画 */
  animation: bubble-up 25s infinite; 
  animation-timing-function: linear;

  /* (关键) 增加 transform 过渡，配合 JS 鼠标互动 */
  transition: transform 0.7s ease-in-out;
}

/* * ------------------------------------------------
 * 7. 【v6 修改】气泡随机化 (使用负延迟)
 * ------------------------------------------------
 */
.bg-bubbles li:nth-child(1) {
  left: 10%;
  width: 40px; height: 40px;
  animation-duration: 22s;
  animation-delay: -5s; /* 负延迟 */
}
.bg-bubbles li:nth-child(2) {
  left: 20%;
  width: 80px; height: 80px;
  animation-duration: 25s;
  animation-delay: -10s; /* 负延迟 */
}
.bg-bubbles li:nth-child(3) {
  left: 25%;
  width: 20px; height: 20px;
  animation-duration: 28s;
  animation-delay: -3s; /* 负延迟 */
}
.bg-bubbles li:nth-child(4) {
  left: 40%;
  width: 60px; height: 60px;
  animation-duration: 20s;
  animation-delay: -8s; /* 负延迟 */
}
.bg-bubbles li:nth-child(5) {
  left: 65%;
  width: 20px; height: 20px;
  animation-duration: 30s;
  animation-delay: -1s; /* 负延迟 */
}
.bg-bubbles li:nth-child(6) {
  left: 75%;
  width: 110px; height: 110px;
  animation-duration: 18s;
  animation-delay: -12s; /* 负延迟 */
}
.bg-bubbles li:nth-child(7) {
  left: 90%;
  width: 70px; height: 70px;
  animation-duration: 23s;
  animation-delay: -15s; /* 负延迟 */
}
.bg-bubbles li:nth-child(8) {
  left: 50%;
  width: 30px; height: 30px;
  animation-duration: 26s;
  animation-delay: -6s; /* 负延迟 */
}
.bg-bubbles li:nth-child(9) {
  left: 80%;
  width: 45px; height: 45px;
  animation-duration: 19s;
  animation-delay: -2s; /* 负延迟 */
}
.bg-bubbles li:nth-child(10) {
  left: 30%;
  width: 90px; height: 90px;
  animation-duration: 24s;
  animation-delay: -18s; /* 负延迟 */
}
</style>