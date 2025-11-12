<template>
    <div>
      <el-breadcrumb separator-class="el-icon-arrow-right">
        <el-breadcrumb-item :to="{path:'/home'}">首页</el-breadcrumb-item>
        <el-breadcrumb-item>修改密码</el-breadcrumb-item>
      </el-breadcrumb>
      
      <el-card class="box-card">
        <div class="form-container">
          <el-form :model="formPw" :rules="formPwRules" ref="refPw" label-width="120px">
            <el-form-item label="新密码" prop="pw"><el-input v-model="formPw.pw" show-password></el-input></el-form-item>
            <el-form-item label="确认密码" prop="cfm"><el-input v-model="formPw.cfm" show-password></el-input></el-form-item>
            <el-form-item>
              <el-button type="primary" @click="submitPw">确定</el-button>
            </el-form-item>
          </el-form>
        </div>
      </el-card>
    
    </div>
    </template>
    
    <script>
    export default {
        data() {
            var validatePw2 = (rule,value,callback) => {
                if (value !== this.formPw.pw) {
                    callback(new Error("两次输入密码不一致"));
                } else {
                    callback();
                }
            };
            return {
                formPw:{pw:"",cfm:""},
                formPwRules:{
                    pw:[{required:true,message:"请输入密码",trigger:"blur"},{min:6,max:16,message:"密码长度应为 6～16 字符",trigger:"blur"}],
                    cfm:[{validator:validatePw2,trigger:"blur"}],
                },
            };
        },
        methods: {
            async submitPw() {
                this.$refs.refPw.validate(async (valid) => {
                    if (!valid) return;
                    let {data:res} = await this.$http.post("/book/user/change-pwd", {username:this.$root.$data.userStatus.userName, password:this.formPw.pw});
                    if (res.code!==200) return this.$message.error(res.msg);
                    this.$message.success("修改密码成功！");
                    this.$router.push("/home");
                });
            },
        },
    };
    </script>
    
    <style lang="less" scoped>
    /* 确保卡片继承我们 global.css 的样式 */
    .box-card {
      margin-top: 20px;
    }
    
    /* 限制表单宽度，使其在卡片中居中显示 */
    .form-container {
      max-width: 600px;
      margin: 0 auto;
      padding-top: 20px; /* 在卡片内部留出一点顶部空间 */
    }
    </style>