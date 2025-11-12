<template>
    <div>
      <el-breadcrumb separator-class="el-icon-arrow-right">
        <el-breadcrumb-item :to="{path:'/home'}">首页</el-breadcrumb-item>
        <el-breadcrumb-item>用户管理</el-breadcrumb-item>
      </el-breadcrumb>
      
      <el-card class="box-card">
        <div class="action-buttons">
          <el-button type="primary" @click="dialogAddOpened=true">新增</el-button>
        </div>
    
        <el-table :data="users" style="width: 100%" stripe border>
          <el-table-column prop="userName" label="用户名" align="center"></el-table-column>
          
          <el-table-column label="用户身份" align="center">
            <template slot-scope="scope">
              <span v-if="$root.$data.roles[scope.row.roleId]">
                {{ $root.$data.roles[scope.row.roleId].n }}
              </span>
              <span v-else>
                未知角色
              </span>
            </template>
          </el-table-column>
    
          <el-table-column label="操作" align="center" width="100">
            <template slot-scope="scope">
              <el-tooltip v-if="scope.row.userId != $root.$data.userStatus.userId" class="item" effect="dark" content="删除用户" placement="top" :enterable="false">
                <el-button type="danger" icon="el-icon-delete" size="mini" @click="deleteUser(scope.row.userId)"></el-button>
              </el-tooltip>
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    
      <el-dialog title="新增用户" :visible.sync="dialogAddOpened" width="50%" :close-on-click-modal="false" @closed="dialogAddClosed">
        <el-form :model="formAdd" :rules="formAddRules" ref="refAdd" label-width="120px">
            <el-form-item label="用户名" prop="username"><el-input v-model="formAdd.username"></el-input></el-form-item>
            <el-form-item label="初始密码" prop="pw"><el-input v-model="formAdd.pw" show-password></el-input></el-form-item>
            <el-form-item label="确认密码" prop="cfm"><el-input v-model="formAdd.cfm" show-password></el-input></el-form-item>
            <el-form-item label="用户身份" prop="roleId"><el-select v-model="formAdd.roleId">
                <el-option v-for="role,roleId in $root.$data.roles" :key="roleId" :label="role.n" :value="roleId"></el-option>
            </el-select></el-form-item>
        </el-form>
        <span slot="footer" class="dialog-footer">
            <el-button @click="dialogAddOpened=false">取消</el-button>
            <el-button type="primary" @click="submitAdd">确定</el-button>
        </span>
      </el-dialog>
    </div>
    </template>
    
    <script>
    // <script> 部分与之前相同，无需更改
    export default {
        data() {
            var validatePw2 = (rule,value,callback) => {
                if (value !== this.formAdd.pw) {
                    callback(new Error("两次输入密码不一致"));
                } else {
                    callback();
                }
            };
            return {
                users:[],
                dialogAddOpened:false,
                formAdd:{username:"",pw:"",cfm:"",roleId:"2"},
                formAddRules:{
                    username:[{required:true,message:"请输入用户名",trigger:"blur"},{min:3,max:10,message:"用户名长度应为 3～10 字符",trigger:"blur"}],
                    pw:[{required:true,message:"请输入密码",trigger:"blur"},{min:6,max:16,message:"密码长度应为 6～16 字符",trigger:"blur"}],
                    cfm:[{validator:validatePw2,trigger:"blur"}],
                },
            };
        },
        methods: {
            async getList() {
                const {data:res} = await this.$http.get("/book/user/list");
                if (res.code!==200) return this.$message.error(res.msg);
                this.users = res.data;
            },
            dialogAddClosed() {
                this.$refs.refAdd.resetFields();
            },
            async submitAdd() {
                this.$refs.refAdd.validate(async (valid) => {
                    if (!valid) return;
                    let {data:res} = await this.$http.post("/book/user/register", {username:this.formAdd.username, password:this.formAdd.pw, roleId:this.formAdd.roleId});
                    if (res.code!==200) return this.$message.error(res.msg);
                    this.$message.success("新增用户成功！");
                    this.getList();
                    this.dialogAddOpened = false;
                });
            },
            deleteUser(id) {
                this.$confirm("此操作将永久删除该用户。是否继续？", "提示", {
                    confirmButtonText:"确定", cancelButtonText:"取消", type:"warning",
                }).then(async () => {
                    const {data:res} = await this.$http.delete("/book/user/"+id);
                    if (res.code!==200) return this.$message.error(res.msg);
                    this.getList();
                    this.$message.success("已删除。");
                }).catch(() => {
                    this.$message.info("已取消操作。");
                });
            },
        },
        created() {
            this.getList();
        },
    };
    </script>
    
    <style lang="less" scoped>
    /* 确保卡片继承我们 global.css 的样式 */
    .box-card {
      margin-top: 20px;
    }
    
    /* 确保按钮和表格之间有间距 */
    .action-buttons {
      margin-bottom: 20px;
    }
    </style>