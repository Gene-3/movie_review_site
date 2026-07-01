package kr.ac.kopo.recommend.controller;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.ConnectException;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseBody;

import com.fasterxml.jackson.databind.ObjectMapper;

import kr.ac.kopo.movie.service.MovieService;
import kr.ac.kopo.movie.vo.MovieVO;

@Controller
public class RecommendController {

	@Autowired
	private MovieService movieService;

	private final ObjectMapper objectMapper = new ObjectMapper();

	@GetMapping("/recommend")
	public String index() {
		return "recommend/index";
	}

	@PostMapping("/recommend/search")
	@ResponseBody
	public Map<String, Object> search(@RequestBody Map<String, Object> requestBody) {
		Map<String, Object> result = new HashMap<>();

		int originalTopK = 10;
		if (requestBody.containsKey("top_k")) {
			originalTopK = ((Number) requestBody.get("top_k")).intValue();
		}

		try {
			Map<String, Object> flaskRequest = new HashMap<>(requestBody);
			flaskRequest.put("top_k", 50);
			// DB 리뷰는 이미 한국어이므로 번역 불필요
			flaskRequest.remove("translate");

			String jsonBody = objectMapper.writeValueAsString(flaskRequest);

			URL url = new URL("http://localhost:5000/api/recommend");
			HttpURLConnection conn = (HttpURLConnection) url.openConnection();
			conn.setRequestMethod("POST");
			conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
			conn.setConnectTimeout(10000);
			conn.setReadTimeout(120000);
			conn.setDoOutput(true);

			try (OutputStream os = conn.getOutputStream()) {
				os.write(jsonBody.getBytes(StandardCharsets.UTF_8));
				os.flush();
			}

			int responseCode = conn.getResponseCode();
			StringBuilder response = new StringBuilder();

			try (BufferedReader br = new BufferedReader(
					new InputStreamReader(
							responseCode >= 400 ? conn.getErrorStream() : conn.getInputStream(),
							StandardCharsets.UTF_8))) {
				String line;
				while ((line = br.readLine()) != null) {
					response.append(line);
				}
			}

			conn.disconnect();

			@SuppressWarnings("unchecked")
			Map<String, Object> apiResult = objectMapper.readValue(response.toString(), Map.class);

			if (Boolean.TRUE.equals(apiResult.get("success"))) {
				@SuppressWarnings("unchecked")
				List<Map<String, Object>> apiResults = (List<Map<String, Object>>) apiResult.get("results");

				if (apiResults != null && !apiResults.isEmpty()) {
					List<MovieVO> dbMovies = movieService.selectAllMovie();
					Map<String, MovieVO> titleMap = new HashMap<>();
					for (MovieVO m : dbMovies) {
						if (m.getTitle() != null) {
							titleMap.put(m.getTitle().toLowerCase().trim(), m);
						}
					}

					List<Map<String, Object>> filtered = new ArrayList<>();
					for (Map<String, Object> item : apiResults) {
						String title = (String) item.get("title");
						if (title == null) continue;

						MovieVO found = titleMap.get(title.toLowerCase().trim());
						if (found != null) {
							item.put("movieNo", found.getNo());
							if (found.getKoreanTitle() != null && !found.getKoreanTitle().isEmpty()) {
								item.put("koreanTitle", found.getKoreanTitle());
							}
							if (found.getPosterUrl() != null) {
								item.put("posterUrl", found.getPosterUrl());
							}
							filtered.add(item);
							if (filtered.size() >= originalTopK) break;
						}
					}

					apiResult.put("results", filtered);
				}
			}

			result.putAll(apiResult);

		} catch (ConnectException e) {
			result.put("success", false);
			result.put("message", "추천 서버가 실행 중이 아닙니다. (start_servers.bat 실행 필요)");
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", "추천 서버 오류: " + e.getMessage());
		}

		return result;
	}

	@GetMapping("/recommend/health")
	@ResponseBody
	public Map<String, Object> health() {
		Map<String, Object> result = new HashMap<>();

		try {
			URL url = new URL("http://localhost:5000/api/health");
			HttpURLConnection conn = (HttpURLConnection) url.openConnection();
			conn.setRequestMethod("GET");
			conn.setConnectTimeout(3000);
			conn.setReadTimeout(3000);

			int responseCode = conn.getResponseCode();
			result.put("online", responseCode == 200);

			conn.disconnect();

		} catch (Exception e) {
			result.put("online", false);
		}

		return result;
	}

}
