package book.service;

import book.entity.UsersRole;
import com.baomidou.mybatisplus.extension.service.IService;

/**
 * @author 杨昆龙
 * 2025/10/13 15:32
 */
public interface UsersRoleService extends IService<UsersRole> {
    UsersRole getByUserId(Integer userId);
}
