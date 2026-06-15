package com.example.bookshop.controller;

import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import net.coobird.thumbnailator.Thumbnails;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.io.File;
import java.io.OutputStream;
import java.nio.file.Paths;

@Controller
@RequiredArgsConstructor
public class FileDownloadController {
    
    private final String CURR_IMAGE_REPO_PATH = "C:\\shopping\\file_repo";

    @GetMapping("/thumbnails")
    public void downloadThumb(@RequestParam String fileName, @RequestParam String goods_id, HttpServletResponse response) {
        try {
            File file = new File(Paths.get(CURR_IMAGE_REPO_PATH, goods_id, "thumbnails", fileName).toString());
            if (!file.exists()) file = new File(Paths.get(CURR_IMAGE_REPO_PATH, goods_id, fileName).toString());

            if (file.exists()) {
                response.setContentType("image/jpeg");
                try (OutputStream out = response.getOutputStream()) {
                    Thumbnails.of(file).size(121, 154).outputFormat("jpg").toOutputStream(out);
                    out.flush();
                }
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            if (!response.isCommitted()) response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}