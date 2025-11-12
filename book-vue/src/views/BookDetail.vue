<template>
  <div class="detail-container">
    <el-breadcrumb separator-class="el-icon-arrow-right">
      <el-breadcrumb-item :to="{ path: '/home' }">首页</el-breadcrumb-item>
      <el-breadcrumb-item>图书信息数据</el-breadcrumb-item>
      <el-breadcrumb-item>图书详细信息</el-breadcrumb-item>
    </el-breadcrumb>

    <div class="page-actions">
      <el-button v-if="$root.$data.canEdit && this.pageStatus === 0" type="primary" @click="addBookDetail">新 增
      </el-button>
      <el-button v-if="this.pageStatus === 0" @click="back">返 回</el-button>
    </div>

    <el-card class="box-card" v-if="this.pageStatus === 1||this.pageStatus===2">
      
      <el-form :model="bookDetail"
               size="small" label-width="auto"
               :disabled="formDisable">

        <el-row>
          <el-col :span=6 :offset=3>
            <el-form-item label="书籍封面" prop="image">
              <font v-if="this.pageStatus===1 && !bookDetail.image">无图片</font>

              <viewer>
                <img v-if="bookDetail.image" class="pic-area"
                     :src="$http.defaults.baseURL + bookDetail.image"/>
              </viewer>

              <template v-if="!formDisable">
                <upload button-txt="上传图片" v-if="$root.$data.canEdit&&!bookDetail.image" path="/detail/"
                        :urlPath="'/detail/upload?id='+bookId+'&image='+bookDetail.image"
                        style="width: 60%;" @uploadSuccess="handleFileUploadSuccess">
                </upload>
                <upload button-txt="更新图片" v-if="$root.$data.canEdit&&bookDetail.image" path="/detail/"
                        :urlPath="'/detail/upload?id='+bookId+'&image='+bookDetail.image"
                        style="width: 60%;" @uploadSuccess="handleFileUploadSuccess">
                </upload>
              </template>
            </el-form-item>
          </el-col>
          <el-col :span=6 :offset=3>
            <el-form-item label="内容简介" prop="introduction">
              <el-input type="textarea" :rows="6" v-model="bookDetail.introduction"></el-input>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span=6 :offset=3>
            <el-form-item label="书 名" prop="name">
              <el-input v-model="bookDetail.bookName" :disabled="true"></el-input>
            </el-form-item>
          </el-col>
          <el-col :span=6 :offset=3>
            <el-form-item label="作 者" prop="author">
              <el-input v-model="bookDetail.bookAuthor" :disabled="true"></el-input>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span=6 :offset=3>
            <el-form-item label="出版社" prop="publisher">
              <el-input v-model="bookDetail.publisher"></el-input>
            </el-form-item>
          </el-col>
          <el-col :span=6 :offset=3>
            <el-form-item label="发行时间" prop="time">
              <el-input v-model="bookDetail.time"></el-input>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>

      <div class="form-actions">
        <el-button v-if="this.$root.$data.canEdit && (this.pageStatus === 1||this.pageStatus===2)"
                   type="primary"
                   @click="editBookDetail">
          {{ buttonName }}
        </el-button>
        <el-button v-if="this.pageStatus === 1|| this.pageStatus===2" @click="back">返 回</el-button>
      </div>

    </el-card>

  </div>
</template>

<script>
// <script> 部分与之前相同，无需更改
import SingleUpload from "@/components/SingleUpload";
import Viewer from "v-viewer";
import Vue from "vue";

Vue.use(Viewer);

export default {
  components: {Upload: SingleUpload},

  data() {
    return {
      // 页面状态:0没有数据，1展示，2修改
      pageStatus: 0,
      buttonName: "编 辑",
      // 是否禁用表单
      formDisable: true,
      //数据是否存在
      isExist: false,
      bookId: 0,
      bookDetail: {
        bookName: '',
        bookAuthor: '',
        publisher: '',
        time: '',
        image: null,
        introduction: ""
      }
    };
  },

  methods: {
    async getBookDetail() {
      this.bookId = this.$route.params["bookId"];
      const {data: res1} = await this.$http.get("/detail/" + this.bookId);
      if (res1.code !== 200) {
        this.pageStatus = 0;
        this.$message.error(res1.msg);
        const {data: res2} = await this.$http.get("/book/" + this.bookId);
        if (res2.code !== 200) {
          this.$message.error(res2.msg);
        }
        this.bookDetail.bookName = res2.data.bookName
        this.bookDetail.bookAuthor = res2.data.bookAuthor
        return
      }
      this.pageStatus = 1;
      this.bookDetail = res1.data;
      this.isExist = true;
    },

    back() {
      this.$router.back();
    },

    addBookDetail() {
      this.pageStatus = 2;//编辑状态
      this.formDisable = false;
      this.buttonName = "保 存";
    },

    // 能够切换编辑/提交表单
    async editBookDetail() {
      this.bookId = this.$route.params["bookId"];
      if (this.formDisable === true) {
        this.pageStatus = 2;
        this.formDisable = false;
        this.buttonName = "保 存";
      } else if (this.pageStatus === 2) {
        this.bookDetail.bookId = this.bookId;
        if (this.isExist) {//修改
          const {data: res} = await this.$http.post("/detail", this.bookDetail);
          if (res.code !== 200) {
            return this.$message.error(res.msg);
          }
          this.$message.success(res.msg);
        } else {//新增
          const {data: res} = await this.$http.put("/detail", this.bookDetail);
          if (res.code !== 200) {
            return this.$message.error(res.msg);
          }
          this.$message.success(res.msg);
          this.isExist = true;
        }
        this.pageStatus = 1;
        this.formDisable = true;
        this.buttonName = "编 辑";
      }
    },

    handleFileUploadSuccess(imgPath) {
      this.bookDetail.image = imgPath;
      this.$message.success("图片上传成功");
    },
  },

  created() {
    this.getBookDetail();
  },
};
</script>

<style lang='less' scoped>
/* 页面顶部操作按钮的间距 */
.page-actions {
  margin-bottom: 20px;
}

/* 详情卡片 */
.box-card {
  /*
    我们之前在 global.css 中设置了 .el-card 的阴影和圆角，
    这里它会自动生效。
  */
  border: 1px solid #EBEEF5; /* 增加一个细边框，质感更好 */
}

/* 书籍封面图片美化 */
.pic-area {
  width: 200px;
  border-radius: 4px; /* 增加小圆角 */
  border: 1px solid #EBEEF5; /* 细边框 */
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1); /* 柔和的阴影，使其“浮起” */
  margin-bottom: 10px; /* 和下方的上传按钮拉开距离 */
}

/* 表单底部操作按钮（保存/返回） */
.form-actions {
  text-align: center; /* 按钮居中 */
  margin-top: 20px; /* 和表单内容拉开距离 */
  border-top: 1px solid #EBEEF5; /* 分割线 */
  padding-top: 20px;
}
</style>