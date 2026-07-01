"""
얼굴 인식 REST API

얼굴 감지: OpenCV FaceDetectorYN (YuNet ONNX 모델)
얼굴 인식: OpenCV DNN 모듈로 SFace ONNX 모델을 직접 로드하여
          얼굴 정렬(Affine 변환) → 특징 벡터 추출 → 코사인 유사도 비교를 직접 구현
"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import cv2
import numpy as np
import base64
import json
import os
import urllib.request

app = FastAPI(title="Face Recognition API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============================================================
# 모델 파일 경로 및 다운로드
# ============================================================
MODEL_DIR = os.path.join(os.path.dirname(__file__), "models")

DETECT_MODEL_FILE = "face_detection_yunet_2023mar.onnx"
RECOGNIZE_MODEL_FILE = "face_recognition_sface_2021dec.onnx"

DETECT_URL = "https://github.com/opencv/opencv_zoo/raw/main/models/face_detection_yunet/face_detection_yunet_2023mar.onnx"
RECOGNIZE_URL = "https://github.com/opencv/opencv_zoo/raw/main/models/face_recognition_sface/face_recognition_sface_2021dec.onnx"

# 모델 객체
detector = None
recognize_net = None

# SFace 모델 입력 크기
RECOGNIZE_INPUT_SIZE = (112, 112)

# 얼굴 매칭 임계값 (코사인 유사도)
MATCH_THRESHOLD = 0.363


def download_models():
    os.makedirs(MODEL_DIR, exist_ok=True)
    for filename, url in [(DETECT_MODEL_FILE, DETECT_URL), (RECOGNIZE_MODEL_FILE, RECOGNIZE_URL)]:
        path = os.path.join(MODEL_DIR, filename)
        if not os.path.exists(path):
            print(f"Downloading {filename}...")
            urllib.request.urlretrieve(url, path)
            print(f"  -> {path}")


def init_models():
    global detector, recognize_net
    download_models()

    detect_path = os.path.join(MODEL_DIR, DETECT_MODEL_FILE)
    recognize_path = os.path.join(MODEL_DIR, RECOGNIZE_MODEL_FILE)

    # 얼굴 감지: FaceDetectorYN (신뢰도 0.85로 높여서 오감지 방지)
    detector = cv2.FaceDetectorYN.create(detect_path, "", (320, 320), 0.85, 0.4, 5000)

    # 얼굴 인식: DNN으로 직접 로드
    recognize_net = cv2.dnn.readNet(recognize_path)

    print("Models loaded successfully")


# ============================================================
# 1. 얼굴 감지 - FaceDetectorYN
# ============================================================
def detect_faces(image: np.ndarray) -> list:
    """이미지에서 얼굴 감지하여 바운딩 박스 + 랜드마크 반환"""
    h, w = image.shape[:2]
    detector.setInputSize((w, h))
    _, raw_faces = detector.detect(image)

    faces = []
    if raw_faces is not None:
        image_area = w * h
        for face in raw_faces:
            x, y, fw, fh = int(face[0]), int(face[1]), int(face[2]), int(face[3])
            score = float(face[14])

            # 이미지 면적 대비 5% 미만 얼굴은 배경 오감지로 판단하여 제외
            face_area = fw * fh
            if face_area / image_area < 0.05:
                continue

            landmarks = [
                (float(face[4]), float(face[5])),
                (float(face[6]), float(face[7])),
                (float(face[8]), float(face[9])),
                (float(face[10]), float(face[11])),
                (float(face[12]), float(face[13])),
            ]
            faces.append({
                "bbox": (x, y, fw, fh),
                "landmarks": landmarks,
                "score": score
            })

    # 얼굴이 여러 개 감지된 경우 가장 크고 신뢰도 높은 것 하나만 선택
    if len(faces) > 1:
        faces.sort(key=lambda f: f["bbox"][2] * f["bbox"][3] * f["score"], reverse=True)
        faces = [faces[0]]

    return faces


# ============================================================
# 2. 얼굴 정렬 - Affine 변환 직접 구현
# ============================================================
STANDARD_LANDMARKS = np.array([
    [38.2946, 51.6963],
    [73.5318, 51.5014],
    [56.0252, 71.7366],
    [41.5493, 92.3655],
    [70.7299, 92.2041],
], dtype=np.float32)


def align_face(image: np.ndarray, landmarks: list) -> np.ndarray:
    """5개 랜드마크로 Affine 변환하여 얼굴을 112x112로 정렬"""
    src = np.array(landmarks, dtype=np.float32)
    transform_matrix = cv2.estimateAffinePartial2D(src, STANDARD_LANDMARKS)[0]
    aligned = cv2.warpAffine(image, transform_matrix, RECOGNIZE_INPUT_SIZE)
    return aligned


# ============================================================
# 3. 얼굴 특징 벡터 추출 - SFace DNN 직접 추론
# ============================================================
def extract_feature(image: np.ndarray, face: dict) -> list:
    """얼굴 정렬 → 전처리 → DNN 추론 → L2 정규화"""
    # 1단계: 랜드마크 기반 얼굴 정렬
    aligned = align_face(image, face["landmarks"])

    # 2단계: 전처리 (blob 생성) - SFace 모델 표준 전처리: 정규화 없이 BGR->RGB만 변환
    blob = cv2.dnn.blobFromImage(
        aligned,
        scalefactor=1.0,
        size=RECOGNIZE_INPUT_SIZE,
        mean=(0, 0, 0),
        swapRB=True,
        crop=False
    )

    # 3단계: DNN 추론
    recognize_net.setInput(blob)
    feature = recognize_net.forward()

    # 4단계: L2 정규화 (단위 벡터로 변환)
    feature = feature.flatten()
    norm = np.linalg.norm(feature)
    if norm > 0:
        feature = feature / norm

    return feature.tolist()


# ============================================================
# 4. 코사인 유사도 - 직접 구현
# ============================================================
def cosine_similarity(vec_a: list, vec_b: list) -> float:
    """두 벡터 간의 코사인 유사도: (A·B) / (||A|| × ||B||)"""
    a = np.array(vec_a, dtype=np.float32)
    b = np.array(vec_b, dtype=np.float32)
    dot_product = np.dot(a, b)
    norm_a = np.linalg.norm(a)
    norm_b = np.linalg.norm(b)
    if norm_a == 0 or norm_b == 0:
        return 0.0
    return float(dot_product / (norm_a * norm_b))


# ============================================================
# 5. 고개 돌리기 라이브니스 체크 - 직접 구현
# ============================================================
def nose_position_ratio(landmarks: list) -> float:
    """
    5점 랜드마크에서 코가 양쪽 눈 사이 어디에 위치하는지 비율로 계산.
    랜드마크 순서: [오른쪽눈, 왼쪽눈, 코, 오른쪽입꼬리, 왼쪽입꼬리]

    정면을 보면 코가 두 눈의 중점 근처에 있어 비율이 약 0.5.
    고개를 좌우로 돌리면 코가 한쪽으로 치우쳐 비율이 0 또는 1에 가까워진다.
    """
    right_eye_x = landmarks[0][0]
    left_eye_x = landmarks[1][0]
    nose_x = landmarks[2][0]

    eye_distance = left_eye_x - right_eye_x
    if abs(eye_distance) < 1e-6:
        return 0.5

    ratio = (nose_x - right_eye_x) / eye_distance
    return float(ratio)


TURN_THRESHOLD = 0.12


# ============================================================
# 유틸리티
# ============================================================
def decode_image(base64_str: str) -> np.ndarray:
    image_data = base64.b64decode(base64_str)
    np_arr = np.frombuffer(image_data, np.uint8)
    img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError("Invalid image data")
    return img


# ============================================================
# API 엔드포인트
# ============================================================
class RegisterRequest(BaseModel):
    username: str
    image: str

class VerifyRequest(BaseModel):
    image: str
    stored_encoding: str

class CheckRequest(BaseModel):
    image: str

class PoseRequest(BaseModel):
    image: str

class TurnCheckRequest(BaseModel):
    image: str
    baseline_ratio: float
    direction: str  # "left" 또는 "right"


@app.on_event("startup")
async def startup():
    init_models()


@app.post("/check")
async def check_face(req: CheckRequest):
    try:
        image = decode_image(req.image)
    except Exception:
        raise HTTPException(status_code=400, detail="유효하지 않은 이미지입니다")

    faces = detect_faces(image)
    h, w = image.shape[:2]

    if len(faces) == 0:
        return {"valid": False, "face_count": 0, "message": "얼굴이 감지되지 않았습니다. 카메라를 정면으로 바라봐주세요."}
    if len(faces) > 1:
        return {"valid": False, "face_count": len(faces), "message": "얼굴이 여러 개 감지되었습니다. 한 명만 촬영해주세요."}

    bbox = faces[0]["bbox"]
    if (bbox[2] * bbox[3]) / (w * h) < 0.03:
        return {"valid": False, "face_count": 1, "message": "얼굴이 너무 작습니다. 카메라에 가까이 다가와주세요."}

    return {"valid": True, "face_count": 1, "score": faces[0]["score"], "message": "얼굴 감지 성공"}


@app.post("/pose")
async def get_pose(req: PoseRequest):
    """현재 프레임의 코 위치 비율(기준값)을 반환. 라이브니스 체크의 시작점으로 사용."""
    try:
        image = decode_image(req.image)
    except Exception:
        raise HTTPException(status_code=400, detail="유효하지 않은 이미지입니다")

    faces = detect_faces(image)
    if len(faces) != 1:
        return {"success": False, "message": "얼굴이 인식되지 않습니다. 정면을 바라봐주세요."}

    ratio = nose_position_ratio(faces[0]["landmarks"])
    return {"success": True, "ratio": ratio}


@app.post("/check-turn")
async def check_turn(req: TurnCheckRequest):
    """
    현재 프레임이 기준 프레임 대비 지정한 방향(왼쪽/오른쪽)으로 충분히 고개를 돌렸는지 실시간 확인.
    direction="left": 사용자 본인 기준 왼쪽으로 회전 (비율 증가)
    direction="right": 사용자 본인 기준 오른쪽으로 회전 (비율 감소)
    """
    try:
        image = decode_image(req.image)
    except Exception:
        raise HTTPException(status_code=400, detail="유효하지 않은 이미지입니다")

    faces = detect_faces(image)
    if len(faces) != 1:
        return {"detected": False, "ratio": None}

    ratio = nose_position_ratio(faces[0]["landmarks"])
    diff = ratio - req.baseline_ratio

    if req.direction == "left":
        detected = diff >= TURN_THRESHOLD
    else:
        detected = diff <= -TURN_THRESHOLD

    return {"detected": detected, "ratio": ratio}


@app.post("/register")
async def register_face(req: RegisterRequest):
    try:
        image = decode_image(req.image)
    except Exception:
        raise HTTPException(status_code=400, detail="유효하지 않은 이미지입니다")

    faces = detect_faces(image)
    if len(faces) == 0:
        raise HTTPException(status_code=400, detail="얼굴이 감지되지 않았습니다")
    if len(faces) > 1:
        raise HTTPException(status_code=400, detail="얼굴이 여러 개 감지되었습니다. 한 명만 촬영해주세요.")

    feature = extract_feature(image, faces[0])
    return {"success": True, "encoding": json.dumps(feature), "message": f"Face registered for {req.username}"}


@app.post("/verify")
async def verify_face(req: VerifyRequest):
    try:
        image = decode_image(req.image)
    except Exception:
        raise HTTPException(status_code=400, detail="유효하지 않은 이미지입니다")

    faces = detect_faces(image)
    if len(faces) == 0:
        return {"matched": False, "message": "얼굴이 감지되지 않았습니다"}
    if len(faces) > 1:
        return {"matched": False, "message": "얼굴이 여러 개 감지되었습니다"}

    current_feature = extract_feature(image, faces[0])
    stored_feature = json.loads(req.stored_encoding)
    score = cosine_similarity(current_feature, stored_feature)

    return {"matched": score >= MATCH_THRESHOLD, "score": score}


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "detector": detector is not None,
        "recognize_model": recognize_net is not None,
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
