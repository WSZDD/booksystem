<template>
  <el-container class="home-container">
    <el-header>
      <div>
        <img
          src="../assets/img/logo.png"
          style="width: 50px; height: 50px;"
        />
        <span>图书管理系统</span>
      </div>
      <div class="right">
        <span>{{ $root.$data.userStatus.userName }}（{{ $root.$data.userStatus.roleName.replace(/（.*）$/, '') }}）</span>
        <el-dropdown @command="neDropdown">
                  <span class="el-dropdown-link">
                    更多<i class="el-icon-arrow-down el-icon--right"></i>
                  </span>
          <el-dropdown-menu slot="dropdown">
            <el-dropdown-item command="pw">修改密码</el-dropdown-item>
            <el-dropdown-item v-if="$root.$data.canEdit" command="list">用户管理</el-dropdown-item>
            <el-dropdown-item @click.native="logout">退出</el-dropdown-item>
          </el-dropdown-menu>
        </el-dropdown>
      </div>
    </el-header>
    <el-container>
      <el-aside :width="isCollapse ? '64px' : '270px'">
        <div class="menu_collapse" @click="isCollapse = !isCollapse">
          |||
        </div>
        <el-menu class="el-menu-vertical-demo" unique-opened
                 @open="handleOpen" @close="handleClose"
                 text-color="#ffffff"
                 active-text-color="#ffffff" 
                 :collapse="isCollapse"
                 :collapse-transition="false" router
                 :default-active="this.$route.path"
                 @select="handleSelect">
          <el-submenu :index="menu1.path" v-for="(menu1, index) in menuList"
                      :key="menu1.name + index" v-if="menu1.path !== '/sys' || $root.$data.canEdit">
            <template slot="title">
              <i :class="menu1.meta.icon" class="menu-icon"></i>
              <span v-text="menu1.name"></span>
            </template>

            <template v-if="menu1.children!=null">
              <el-menu-item
                :index="menu2.path"
                v-for="(menu2, index) in menu1.children"
                :key="menu2.name + index"
                v-if="menu2.hidden">
                <i class="el-icon-menu"></i>
                <span>{{ menu2.name }}</span>
              </el-menu-item>
            </template>

          </el-submenu>
        </el-menu>
      </el-aside>
      <el-container>
        <el-main>
          <router-view></router-view>
        </el-main>

        <el-footer>
          <span>Copyright © 2025 BIT-GAUSS-Group2</span>
        </el-footer>

      </el-container>
    </el-container>
  </el-container>
</template>

<script>
// <script> 部分没有变化
import bus from '../utils/eventBus'

export default {
  components: {},
  data() {
    return {
      menuList: [],// 左侧菜单列表
      isCollapse: false,// 是否折叠左侧菜单
      lastPath: ''
    };
  },
  methods: {
    // 退出登录按钮点击事件
    async logout() {
      let {data: res} = await this.$http.post("/book/user/logout", {});
      this.$message.success(res.msg);
      // 清空jwt令牌
      window.sessionStorage.clear();
      // 重新跳转到登录页面
      await this.$router.push("/login");
      this.$root.$data.userStatus = {};
      this.$root.clearLogin();
    },
    async checkUserStatus() {
      if (!(await this.$root.checkLogin())) {
        this.$message.error("未登录！");
        await this.$router.push("/login");
      }
    },

    // 获取所有菜单
    getMenuList() {
      this.menuList = this.$router.options.routes.filter(
        (route) => route.hidden
      );
    },

    handleOpen(key, keyPath) {
      console.log('open')
      console.log(key, keyPath);
    },
    handleClose(key, keyPath) {
      console.log('close')
      console.log(key, keyPath);
    },

    handleSelect(key, keyPath) {
      if (key === '/test') {
        bus.$emit('flush')
      }
      console.log('select')
      console.log(key, keyPath)
    },

    neDropdown(command) {
      switch (command) {
        case "pw":
          this.$router.push("/user/pwd");
          break;
        case "list":
          this.$router.push("/user/list");
          break;
      }
    }
  },
  created() {
    //获取菜单列表
    this.getMenuList();
    this.checkUserStatus();
  },
};
</script>

<style lang='less' scoped>
/* * ------------------------------------------------
 * 1. 定义学校 VI 色彩规范 (CSS 变量)
 * ------------------------------------------------
 */
.home-container {
  height: 100%;

  // -- 定义主色调
  --color-school-dark-green: #005B30; // 墨绿色 (用作背景)
  --color-school-bit-green: #3D9A4F; // 北理绿 (用作高亮/激活)
  --color-school-brown: #A13E0B; // 褐色 (用作点缀)

  // -- 定义明度色阶 (基于墨绿色背景)
  --color-dark-green-lighter: #007a40; // 稍亮 (用于 Hover)
  
  /* --- 【新增】修复二级菜单BUG --- */
  --color-dark-green-nested: #004a26; // 稍暗 (用于二级菜单背景)

  // -- 定义文字颜色
  --color-text-on-dark-primary: #FFFFFF; // 深色背景上的主文字 (白色)
  --color-text-on-dark-secondary: #E0E6F0; // 深色背景上的次要文字 (淡白/灰)

  // -- 定义内容区背景
  --color-content-bg: #F4F7FA; // 现代的浅灰色背景
}

/* * ------------------------------------------------
 * 2. 应用规范到 Header (标题栏)
 * ------------------------------------------------
 */
.el-header {
  background-color: var(--color-school-dark-green); // 使用墨绿色背景
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-left: 5px;
  color: var(--color-text-on-dark-primary); // 白色文字
  font-size: 20px;

  > div {
    display: flex;
    align-items: center;
    span {
      margin-left: 15px;
    }
  }

  .right {
    font-size: 14px;
    color: var(--color-text-on-dark-secondary); // 次要文字用稍暗的白色

    .el-dropdown {
      color: var(--color-text-on-dark-secondary); // 下拉菜单文字
    }
  }
}

/* * ------------------------------------------------
 * 3. 应用规范到 Aside & Menu (侧边栏和菜单)
 * ------------------------------------------------
 */
.el-aside {
  background-color: var(--color-school-dark-green); // 使用墨绿色背景
  transition: width 0.3s; // 平滑折叠过渡

  .el-menu {
    border-right: none; // 去除菜单边框
    background-color: transparent; // 继承 .el-aside 的背景色
  }

  // 菜单项 (非激活)
  .el-menu-item,
  /deep/ .el-submenu__title {
    &:hover {
      background-color: var(--color-dark-green-lighter) !important; // 悬停：使用墨绿亮色
    }
  }
  
  // 菜单项 (激活)
  .el-menu-item.is-active {
    background-color: var(--color-school-bit-green) !important; // 激活：使用“北理绿”
    color: var(--color-text-on-dark-primary) !important; // 激活文字保持白色
  }

  /* * --- 【新增】修复二级菜单背景变白问题 ---
   * (Element UI 默认会给展开的子菜单一个白色背景)
   * 我们强制它使用 "稍暗墨绿色"
   */
  /deep/ .el-submenu .el-menu-item {
    background-color: var(--color-dark-green-nested) !important;
    
    &:hover {
      background-color: var(--color-dark-green-lighter) !important; // 悬停时，使用“稍亮”色
    }
  }
}

/* 菜单折叠标志的样式 */
.menu_collapse {
  background-color: var(--color-school-brown); // 折叠按钮：使用褐色
  text-align: center;
  letter-spacing: 0.2em;
  font-size: 10px;
  line-height: 24px;
  color: var(--color-text-on-dark-primary); // 白色 "|||"
  cursor: pointer;
  
  &:hover {
    opacity: 0.85; // 悬停时稍稍变暗
  }
}


/* * ------------------------------------------------
 * 4. 应用规范到 Main & Footer (内容区和页脚)
 * ------------------------------------------------
 */
.el-main {
  background-color: var(--color-content-bg); // 浅灰背景
}

.el-footer {
  background-color: var(--color-content-bg); // 浅灰背景
  height: 30px !important;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  color: #909399; // 页脚版权文字
}

/* * ------------------------------------------------
 * 5. 辅助样式 (图标)
 * ------------------------------------------------
 */
.menu-icon {
  margin-right: 5px;
  width: 12px;
}
</style>