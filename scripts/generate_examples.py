"""
Generate 36 composition example images (3 per guide × 12 guides) via Higgsfield Soul API.
Outputs: assets/examples/{guide_id}_{1,2,3}.jpg  (resized to 1280×720, JPEG 80%)

Run from the composition-coach project root:
  python scripts/generate_examples.py

Requires:
  pip install curl_cffi python-dotenv Pillow
"""

import io
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

from dotenv import load_dotenv
from PIL import Image

try:
    from curl_cffi import requests as creq
except ImportError:
    sys.exit("curl_cffi not installed. Run: pip install curl_cffi")

# ── Config ─────────────────────────────────────────────────────────────────────

load_dotenv()
API_KEY    = os.getenv("HF_API_KEY")
API_SECRET = os.getenv("HF_API_SECRET")

if not API_KEY or not API_SECRET:
    sys.exit("Missing HF_API_KEY or HF_API_SECRET in .env")

BASE         = "https://platform.higgsfield.ai"
SIZE         = "2048x1152"   # confirmed working enum value (16:9)
POLL_WAIT    = 3             # seconds between polls
MAX_POLL     = 180           # give up after 3 minutes per image
MAX_WORKERS  = 3             # API allows max 4 concurrent; 3 is safe
OUTPUT_DIR   = Path("assets/examples")
SAVE_SIZE    = (1280, 720)   # resize before bundling (keeps APK manageable)
SAVE_QUALITY = 80

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


def _session():
    return creq.Session(
        impersonate="chrome",
        timeout=60,
        headers={
            "hf-api-key": API_KEY,
            "hf-secret":  API_SECRET,
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
    )


# ── Prompts ────────────────────────────────────────────────────────────────────

JOBS = [
    # (guide_id, 1-based index, prompt)

    ("rule_of_thirds", 1,
     "Portrait photograph of a woman standing on the left third of the frame looking right across open space, shallow depth of field bokeh background, professional DSLR photography, photorealistic"),
    ("rule_of_thirds", 2,
     "Landscape photograph with dramatic storm clouds filling the upper two thirds of the sky, golden wheat field on the lower third, golden hour light, photorealistic"),
    ("rule_of_thirds", 3,
     "A lone oak tree positioned on the right vertical third of the frame, vast snowy winter field, minimalist composition, photorealistic"),

    ("leading_lines", 1,
     "Country road entering from the bottom left corner curving into the distance toward a lone figure on the horizon, golden hour low angle shot, photorealistic"),
    ("leading_lines", 2,
     "Long arched stone corridor with repeating columns converging to a vanishing point at a door in the distance, architectural photography, photorealistic"),
    ("leading_lines", 3,
     "Wooden fence line running diagonally across a green field toward a vibrant sunset on the horizon, low angle shot, photorealistic"),

    ("diagonal_lines", 1,
     "Railway tracks cutting diagonally from bottom right to top left across the frame, low angle close shot, photorealistic"),
    ("diagonal_lines", 2,
     "Young woman's outstretched arm pointing diagonally across the frame, candid street photography, natural light, photorealistic"),
    ("diagonal_lines", 3,
     "Row of sunflowers all leaning together in the wind creating a strong diagonal line, golden hour, photorealistic"),

    ("negative_space", 1,
     "Single seagull in flight against a flat overcast grey sky, bird placed in the bottom left third of the frame, large expanse of empty sky, photorealistic"),
    ("negative_space", 2,
     "Lone person sitting on the edge of a beach, small figure dwarfed by vast open ocean filling two thirds of the frame, photorealistic"),
    ("negative_space", 3,
     "White ceramic coffee cup on a white marble surface photographed from directly above, minimalist, large expanse of clean white space, photorealistic"),

    ("frame_within_frame", 1,
     "Stone bridge arch framing a small rowing boat on a calm river visible below in the opening, reflections in water, photorealistic"),
    ("frame_within_frame", 2,
     "Two ancient oak trees whose canopies form a natural archway over a winding forest path, soft dappled light filtering through, photorealistic"),
    ("frame_within_frame", 3,
     "Person photographed through an open cottage window from outside, warm golden interior light, photorealistic"),

    ("foreground_depth", 1,
     "Purple lavender flowers in sharp focus filling the foreground, stone cottage softly blurred in the far distance, landscape photography, photorealistic"),
    ("foreground_depth", 2,
     "Wet beach pebbles in sharp focus filling the bottom third of the frame, old wooden pier receding into morning mist behind, photorealistic"),
    ("foreground_depth", 3,
     "Man's shoes and long shadow in sharp focus in the foreground, busy outdoor market stretching into the background, street photography, photorealistic"),

    ("triangular", 1,
     "Three friends posed casually, one slightly in front and elevated, two behind on either side forming a natural triangle, candid portrait, photorealistic"),
    ("triangular", 2,
     "Snow-capped mountain peak forming a clear triangle pointing upward, base filling the bottom corners of the frame, blue sky background, photorealistic"),
    ("triangular", 3,
     "Three candles of different heights on a dark wooden table, asymmetric triangular arrangement, warm candlelight glow, photorealistic"),

    ("symmetry", 1,
     "Mountain range perfectly reflected in a glass-calm alpine lake at dawn, horizon exactly at the centre of the frame, perfect bilateral symmetry, photorealistic"),
    ("symmetry", 2,
     "Long tiled corridor with matching doors receding symmetrically to a vanishing point, perfect bilateral symmetry, photorealistic"),
    ("symmetry", 3,
     "Gothic cathedral interior shot from the centre aisle, arches and windows mirroring perfectly on both sides, photorealistic"),

    ("fill_the_frame", 1,
     "Sunflower filling the entire frame completely, petals cropped at all four edges, vibrant yellow, macro photography, photorealistic"),
    ("fill_the_frame", 2,
     "Close-up portrait filling the entire frame, eyes in the upper third, chin at the bottom edge, forehead cropped out, photorealistic"),
    ("fill_the_frame", 3,
     "Aged red brick wall texture filling the entire frame edge to edge, no sky no subject, only detailed texture, photorealistic"),

    ("rule_of_odds", 1,
     "Three terracotta plant pots of different sizes arranged on a stone cottage doorstep, warm afternoon light, photorealistic"),
    ("rule_of_odds", 2,
     "Five wooden fishing boats reflected in a calm harbour at golden dusk, photorealistic"),
    ("rule_of_odds", 3,
     "Three women laughing together, one in sharp focus close up, two softly blurred behind her, candid portrait, photorealistic"),

    ("phi_grid", 1,
     "Portrait with the subject's nearest eye placed precisely on the golden ratio grid intersection point, studio photography, photorealistic"),
    ("phi_grid", 2,
     "Tall lighthouse positioned on the phi grid vertical line, dramatic stormy sea filling the wider section of the frame, photorealistic"),
    ("phi_grid", 3,
     "Elegant flower arrangement as the main subject placed on the phi grid intersection, soft natural side light, photorealistic"),

    ("golden_spiral", 1,
     "Iron spiral staircase photographed from directly above, elegant handrail forming a perfect golden spiral, architectural photography, photorealistic"),
    ("golden_spiral", 2,
     "Winding coastal cliff path photographed from high above, path curling toward a lone walker far below, aerial perspective, photorealistic"),
    ("golden_spiral", 3,
     "Red rose photographed from directly above, natural petal spiral arrangement clearly visible, macro photography, photorealistic"),
]

# ── API helpers ────────────────────────────────────────────────────────────────

def _retry(fn, tries=4):
    for attempt in range(tries):
        try:
            return fn()
        except Exception as e:
            print(f"  [retry {attempt + 1}] {type(e).__name__}: {e}")
            time.sleep(2.5)
    return None


def submit_job(sess, prompt):
    for attempt in range(8):
        r = _retry(lambda: sess.post(
            f"{BASE}/v1/text2image/soul",
            json={"params": {"prompt": prompt, "width_and_height": SIZE}},
        ))
        if not r:
            return None
        if r.status_code == 400 and "Maximum number of concurrent" in (r.text or ""):
            wait = 15 * (attempt + 1)
            print(f"  [concurrent limit] waiting {wait}s for a slot to free up...")
            time.sleep(wait)
            continue
        if r.status_code >= 400:
            print(f"  [submit error {r.status_code}] {r.text[:200]}")
            return None
        job_set_id = (r.json() or {}).get("id")
        return job_set_id
    print("  [submit failed] could not get a slot after 8 attempts")
    return None


def poll_for_url(sess, job_set_id):
    start = time.time()
    terminal = {"completed", "failed", "nsfw", "canceled"}
    while time.time() - start < MAX_POLL:
        time.sleep(POLL_WAIT)
        pr = _retry(lambda: sess.get(f"{BASE}/v1/job-sets/{job_set_id}"))
        if not pr or pr.status_code >= 400:
            continue
        for job in (pr.json().get("jobs") or []):
            status = job.get("status")
            if status == "completed":
                return ((job.get("results") or {}).get("raw") or {}).get("url")
            if status in terminal:
                print(f"  [job ended: {status}]")
                return None
    print(f"  [poll timed out after {MAX_POLL}s]")
    return None


def download_and_save(sess, url, out_path):
    r = _retry(lambda: sess.get(url))
    if not r or r.status_code >= 400:
        return False
    img = Image.open(io.BytesIO(r.content)).convert("RGB")
    img = img.resize(SAVE_SIZE, Image.LANCZOS)
    img.save(out_path, "JPEG", quality=SAVE_QUALITY, optimize=True)
    return True


# ── Per-job worker ─────────────────────────────────────────────────────────────

def run_job(guide_id, idx, prompt):
    out = OUTPUT_DIR / f"{guide_id}_{idx}.jpg"
    if out.exists():
        print(f"[skip]  {out.name} already exists")
        return True

    sess = _session()
    print(f"[submit] {guide_id}_{idx} ...")
    job_set_id = submit_job(sess, prompt)
    if not job_set_id:
        print(f"[FAIL]  {guide_id}_{idx}: no job set id")
        return False

    print(f"[poll]  {guide_id}_{idx} (job-set {job_set_id[:8]}...)")
    url = poll_for_url(sess, job_set_id)
    if not url:
        print(f"[FAIL]  {guide_id}_{idx}: no image url")
        return False

    ok = download_and_save(sess, url, out)
    if ok:
        size_kb = out.stat().st_size // 1024
        print(f"[done]  {out.name}  ({size_kb} KB)")
    else:
        print(f"[FAIL]  {guide_id}_{idx}: download failed")
    return ok


# ── Main ───────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    # Skip already-generated images so the script is safely re-runnable
    todo = [(g, i, p) for g, i, p in JOBS
            if not (OUTPUT_DIR / f"{g}_{i}.jpg").exists()]

    if not todo:
        print("All 36 images already exist. Nothing to do.")
        sys.exit(0)

    print(f"Generating {len(todo)} image(s)  ->  {OUTPUT_DIR.resolve()}")
    print(f"Using {MAX_WORKERS} concurrent workers, polling every {POLL_WAIT}s\n")

    done_count = failed_count = 0
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        futures = {pool.submit(run_job, g, i, p): (g, i) for g, i, p in todo}
        for f in as_completed(futures):
            try:
                ok = f.result()
                if ok:
                    done_count += 1
                else:
                    failed_count += 1
            except Exception as e:
                g, i = futures[f]
                print(f"[ERROR] {g}_{i}: {e}")
                failed_count += 1

    print(f"\n{'='*50}")
    print(f"Done: {done_count} saved, {failed_count} failed")
    if failed_count:
        print("Re-run the script — it skips already-saved images and only retries failures.")
    else:
        print("All images ready. Now:")
        print("  1. Add assets/examples/ to pubspec.yaml")
        print("  2. Rebuild the APK")
