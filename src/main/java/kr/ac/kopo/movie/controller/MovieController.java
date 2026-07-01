package kr.ac.kopo.movie.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.Map;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cast.service.CastService;
import kr.ac.kopo.favorite.service.FavoriteService;
import kr.ac.kopo.movie.service.MovieService;
import kr.ac.kopo.movie.vo.MovieVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.review.vo.ReviewVO;
import kr.ac.kopo.user.vo.UserVO;

@Controller
public class MovieController {

	@Autowired private MovieService movieService;
	@Autowired private ReviewService reviewService;
	@Autowired private CastService castService;
	@Autowired private FavoriteService favoriteService;

	private static final int PAGE_SIZE = 20;

	private static final Map<String, String> GENRE_KO_EN = new HashMap<>();
	static {
		GENRE_KO_EN.put("드라마", "Drama");
		GENRE_KO_EN.put("액션", "Action");
		GENRE_KO_EN.put("코미디", "Comedy");
		GENRE_KO_EN.put("SF", "Sci-Fi");
		GENRE_KO_EN.put("범죄", "Crime");
		GENRE_KO_EN.put("스릴러", "Thriller");
		GENRE_KO_EN.put("로맨스", "Romance");
		GENRE_KO_EN.put("애니메이션", "Animation");
		GENRE_KO_EN.put("판타지", "Fantasy");
		GENRE_KO_EN.put("공포", "Horror");
		GENRE_KO_EN.put("전쟁", "War");
		GENRE_KO_EN.put("역사", "History");
		GENRE_KO_EN.put("음악", "Music");
		GENRE_KO_EN.put("미스터리", "Mystery");
	}

	private String toEnglishGenre(String g) {
		return GENRE_KO_EN.getOrDefault(g, g);
	}

	// DB에 저장된 영어 장르 → 한글 표시명 (장르 태그 표시 및 페이지 제목에 사용)
	private static final Map<String, String> GENRE_EN_KO = new HashMap<>();
	static {
		GENRE_EN_KO.put("Drama", "드라마");
		GENRE_EN_KO.put("Action", "액션");
		GENRE_EN_KO.put("Comedy", "코미디");
		GENRE_EN_KO.put("Sci-Fi", "SF");
		GENRE_EN_KO.put("Crime", "범죄");
		GENRE_EN_KO.put("Thriller", "스릴러");
		GENRE_EN_KO.put("Romance", "로맨스");
		GENRE_EN_KO.put("Animation", "애니메이션");
		GENRE_EN_KO.put("Fantasy", "판타지");
		GENRE_EN_KO.put("Horror", "공포");
		GENRE_EN_KO.put("War", "전쟁");
		GENRE_EN_KO.put("History", "역사");
		GENRE_EN_KO.put("Music", "음악");
		GENRE_EN_KO.put("Mystery", "미스터리");
		GENRE_EN_KO.put("Adventure", "모험");
		GENRE_EN_KO.put("Biography", "전기");
		GENRE_EN_KO.put("Family", "가족");
		GENRE_EN_KO.put("Western", "서부극");
		GENRE_EN_KO.put("Sport", "스포츠");
		GENRE_EN_KO.put("Sports", "스포츠");
		GENRE_EN_KO.put("Musical", "뮤지컬");
		GENRE_EN_KO.put("Film-Noir", "느와르");
		GENRE_EN_KO.put("Satire", "풍자");
	}

	// 장르 파라미터(영어/한글 모두)를 한글 표시명으로. 한글이면 그대로 통과.
	private String toKoreanGenre(String g) {
		return GENRE_EN_KO.getOrDefault(g, g);
	}

	// 모든 JSP(list/detail)에서 ${genreKo[영어장르]}로 한글명을 조회할 수 있게 노출
	@ModelAttribute("genreKo")
	public Map<String, String> genreKoMap() {
		return GENRE_EN_KO;
	}

	@GetMapping("/movie")
	public String listMovie(
			@RequestParam(value = "search", required = false) String search,
			@RequestParam(value = "genre", required = false) String genre,
			@RequestParam(value = "country", required = false) String country,
			@RequestParam(value = "actor", required = false) String actor,
			@RequestParam(value = "director", required = false) String director,
			@RequestParam(value = "view", required = false) String view,
			@RequestParam(value = "sort", defaultValue = "rating") String sort,
			@RequestParam(value = "page", defaultValue = "0") int page,
			Model model) {

		List<MovieVO> movieList;

		if (actor != null && !actor.trim().isEmpty()) {
			movieList = castService.searchMoviesByActor(actor.trim());
			model.addAttribute("pageTitle", "'" + actor + "' 출연 영화");
			model.addAttribute("actor", actor);
		} else if (director != null && !director.trim().isEmpty()) {
			movieList = movieService.selectByDirector(director.trim());
			model.addAttribute("pageTitle", "'" + director + "' 감독 영화");
			model.addAttribute("director", director);
		} else if ("top".equals(view)) {
			movieList = movieService.selectTopRated();
			model.addAttribute("pageTitle", "⭐ 평점 TOP 10");
		} else if ("reviewed".equals(view)) {
			movieList = movieService.selectListSorted("reviews", 0, movieService.selectTotalCount());
			model.addAttribute("pageTitle", "💬 리뷰 많은 영화");
		} else if (search != null && !search.trim().isEmpty()) {
			movieList = movieService.searchMovie(search.trim());
			model.addAttribute("pageTitle", "'" + search + "' 검색 결과");
		} else if (genre != null && !genre.trim().isEmpty()) {
			String enGenre = toEnglishGenre(genre.trim());
			if ("KR".equals(country)) {
				movieList = movieService.selectKoreanByGenre(enGenre, 1000);
				model.addAttribute("pageTitle", "한국 " + toKoreanGenre(genre) + " 영화");
			} else {
				movieList = movieService.selectByGenre(enGenre);
				model.addAttribute("pageTitle", toKoreanGenre(genre) + " 영화");
			}
		} else {
			movieList = movieService.selectListSorted(sort, page, PAGE_SIZE);
			int totalCount = movieService.selectTotalCount();
			model.addAttribute("pageTitle", "전체 영화");
			model.addAttribute("totalMovieCount", totalCount);
			if (page == 0) {
				model.addAttribute("newMovies", movieService.selectNewMovies());
				model.addAttribute("topRated", movieService.selectTopRated());
				model.addAttribute("mostReviewed", movieService.selectMostReviewed());
				model.addAttribute("koreanMovies", movieService.selectKoreanByGenre("Drama", 10));
				model.addAttribute("actionMovies", movieService.selectByGenreLimit("Action", 10));
				model.addAttribute("animeMovies", movieService.selectByGenreLimit("Animation", 10));
				model.addAttribute("thrillerMovies", movieService.selectByGenreLimit("Thriller", 10));
			}
			model.addAttribute("currentPage", page);
			model.addAttribute("hasMore", (page + 1) * PAGE_SIZE < totalCount);
		}

		model.addAttribute("movieList", movieList);
		model.addAttribute("search", search);
		model.addAttribute("genre", genre);
		model.addAttribute("sort", sort);

		return "movie/list";
	}

	@GetMapping("/movie/{no}")
	public String detailMovie(@PathVariable("no") int movieNo, Model model, HttpSession session,
			jakarta.servlet.http.HttpServletResponse response) throws java.io.IOException {
		MovieVO movie = movieService.selectMovieByNo(movieNo);
		if (movie == null) {
			response.sendError(jakarta.servlet.http.HttpServletResponse.SC_NOT_FOUND, "영화를 찾을 수 없습니다");
			return null;
		}

		List<ReviewVO> reviewList = reviewService.selectReviewsByMovie(movieNo);

		model.addAttribute("movie", movie);
		model.addAttribute("reviewList", reviewList);
		model.addAttribute("castList", castService.selectCastByMovie(movieNo));

		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser != null) {
			model.addAttribute("isFavorite", favoriteService.isFavorite(loginUser.getNo(), movieNo));
			ReviewVO myReview = reviewService.selectMyReview(loginUser.getNo(), movieNo);
			model.addAttribute("alreadyReviewed", myReview != null);
			model.addAttribute("myReview", myReview);
		} else {
			model.addAttribute("isFavorite", false);
			model.addAttribute("alreadyReviewed", false);
		}
		return "movie/detail";
	}

	@GetMapping("/movie/autocomplete")
	@ResponseBody
	public List<MovieVO> autocomplete(@RequestParam("q") String q) {
		return movieService.selectForAutocomplete(q);
	}

	@GetMapping("/user/mypage")
	public String mypage(Model model, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) return "redirect:/user/login";

		model.addAttribute("myReviews", reviewService.selectReviewsByUser(loginUser.getNo()));
		model.addAttribute("myFavorites", favoriteService.getFavoriteMovies(loginUser.getNo()));
		return "user/mypage";
	}
}
