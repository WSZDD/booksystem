package book.vo;

import lombok.Data;

import java.util.List;

/**
 * @author 杨昆龙
 * @date 2025/10/15 19:31
 */
@Data
public class BookSearchReqData {
    private String bookName;

    private String bookAuthor;
}
