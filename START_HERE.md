# 시작하기 (처음 한 번만)

## 1. 폴더 열기
이 폴더를 원하는 위치(예: `C:\Users\내이름\projects\`)에 두고 VS Code에서 **파일 → 폴더 열기**로 엽니다.

## 2. conda 환경 만들기
VS Code 터미널(`` Ctrl+` ``)에서:
```bash
conda env create -f environment.yml
conda activate hm-analysis
```
그다음 `Ctrl+Shift+P` → **Python: Select Interpreter** → `hm-analysis`를 선택하세요.

## 3. 데이터 받기 (Kaggle)
1. kaggle.com에 가입하고 로그인합니다.
2. https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations 에서 **Rules** 탭 → 규칙에 동의(**I Understand and Accept**)
3. **Data** 탭에서 아래 **CSV 3개만** 받습니다.
   - `articles.csv`
   - `customers.csv`
   - `transactions_train.csv` (약 3.5GB)
   > ⚠ "Download All"은 누르지 마세요. 상품 이미지(images 폴더)까지 수십 GB를 받게 돼요.
4. 받은 파일 3개를 `data/raw/` 폴더에 넣습니다.

## 4. 데이터베이스 만들기
```bash
python src/build_db.py --sample 0.1
```
고객 10%만 뽑은 연습용 DB(`data/hm_sample.duckdb`)가 만들어지고, 행 수와 카테고리 목록이 출력되면 성공이에요.
연습은 샘플로 하고, 최종 결과를 낼 때 `python src/build_db.py`로 전체 DB를 만드세요.
(`run_sql.py`와 노트북은 샘플 DB가 있으면 샘플을 먼저 씁니다. 전체로 돌리려면 `--full`을 붙이거나 샘플 DB 파일을 지우세요.)

## 5. 첫 분석 실행
```bash
python src/run_sql.py sql/01_category_sales.sql
```
그다음 `notebooks/01_eda_category_sales.ipynb`를 열고 위에서부터 실행(`Shift+Enter`)하세요.
처음 실행할 때 커널을 고르라고 하면 `hm-analysis`를 선택합니다.

## 6. GitHub에 올리기
```bash
git init
git add .
git commit -m "프로젝트 시작: H&M 스포츠웨어 분석"
```
GitHub에서 `hm-sportswear-analysis` 저장소를 만들고 안내에 나오는 `git remote add ...`, `git push -u origin main`을 실행하세요.
`.gitignore` 덕분에 큰 데이터 파일은 올라가지 않아요.

## 이후 순서
`docs/analysis_plan.md`의 일정표대로 `sql/02` → `03` → `04` → `05`를 직접 작성해 나가면 됩니다.
막히면 VS Code의 Claude에게 "02번 쿼리 짜봤는데 리뷰해줘"라고 물어보세요. (`CLAUDE.md`에 힌트 위주로 도와달라고 적어 두었어요)
