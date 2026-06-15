package com.example.bookshop.service;

import com.example.bookshop.dto.ImageFileDto;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@Service
public class FileService {
    private final String CURR_IMAGE_REPO_PATH = "C:\\shopping\\file_repo";

    public List<ImageFileDto> upload(List<MultipartFile> files) throws IOException {
        List<ImageFileDto> fileList = new ArrayList<>();
        for (MultipartFile mFile : files) {
            if (mFile.isEmpty()) continue;
            String originalFileName = mFile.getOriginalFilename();
            File file = new File(CURR_IMAGE_REPO_PATH + "\\temp\\" + originalFileName);
            if (!file.getParentFile().exists()) file.getParentFile().mkdirs();
            mFile.transferTo(file);
            
            ImageFileDto dto = new ImageFileDto();
            dto.setFileName(originalFileName);
            fileList.add(dto);
        }
        return fileList;
    }
}