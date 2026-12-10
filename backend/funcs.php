
<?php

// ==========================================
// 1. MEMBACA DATABASE PENGETAHUAN
// ==========================================

function load_data($file_name) {
    if (!file_exists($file_name)) {
        return false;
    }

    $json_data = file_get_contents($file_name);

    if ($json_data === false) {
        return false;
    }

    $data = json_decode($json_data, true);

    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) {
        return false;
    }

    return $data;
}

// ==========================================
// 2. NORMALISASI KALIMAT
// ==========================================

function normalize($input) {
    $input = mb_strtolower(trim($input), 'UTF-8');
    $input = preg_replace('/[^\p{L}\p{N}\s]/u', ' ', $input);
    $input = preg_replace('/\s+/', ' ', $input);

    return trim($input);
}

// ==========================================
// 3. MEMILIH JAWABAN ACAK
// ==========================================

function random_response($responses) {
    if (!is_array($responses) || count($responses) === 0) {
        return "Maaf Admin, jawaban untuk pertanyaan ini belum tersedia.";
    }

    return $responses[array_rand($responses)];
}

// ==========================================
// 4. MENGHITUNG KEMIRIPAN KATA
// ==========================================

function word_similarity($input, $pattern) {
    $inputWords = array_unique(explode(' ', normalize($input)));
    $patternWords = array_unique(explode(' ', normalize($pattern)));

    $inputWords = array_filter($inputWords);
    $patternWords = array_filter($patternWords);

    if (count($inputWords) === 0 || count($patternWords) === 0) {
        return 0;
    }

    $sameWords = count(array_intersect($inputWords, $patternWords));

    $totalWords = count(array_unique(
        array_merge($inputWords, $patternWords)
    ));

    if ($totalWords === 0) {
        return 0;
    }

    return ($sameWords / $totalWords) * 100;
}

// ==========================================
// 5. MENGHITUNG KEMIRIPAN KALIMAT
// ==========================================

function calculate_similarity($input, $pattern) {
    $input = normalize($input);
    $pattern = normalize($pattern);

    if ($input === $pattern) {
        return 100;
    }

    if ($input === '' || $pattern === '') {
        return 0;
    }

    similar_text($input, $pattern, $textScore);

    $wordScore = word_similarity($input, $pattern);

    // Kombinasi kemiripan teks dan kata
    return ($textScore * 0.4) + ($wordScore * 0.6);
}

// ==========================================
// 6. MENCARI JAWABAN CHATBOT
// ==========================================

function get_response($input, $qna) {
    $normalizedInput = normalize($input);

    if ($normalizedInput === '') {
        return "Silakan masukkan pertanyaan terlebih dahulu, Admin.";
    }

    if (!is_array($qna) || count($qna) === 0) {
        return "Maaf Admin, database pengetahuan belum tersedia.";
    }

    // PRIORITAS 1: Kecocokan kalimat persis
    foreach ($qna as $item) {
        if (
            !isset($item["input"]) ||
            !is_array($item["input"])
        ) {
            continue;
        }

        foreach ($item["input"] as $pattern) {
            if ($normalizedInput === normalize($pattern)) {
                return random_response($item["response"] ?? []);
            }
        }
    }

    // PRIORITAS 2: Cari kategori dengan skor tertinggi
    $categoryScores = [];

    foreach ($qna as $index => $item) {
        if (
            !isset($item["input"]) ||
            !is_array($item["input"])
        ) {
            continue;
        }

        $bestCategoryScore = 0;

        foreach ($item["input"] as $pattern) {
            $score = calculate_similarity(
                $normalizedInput,
                $pattern
            );

            if ($score > $bestCategoryScore) {
                $bestCategoryScore = $score;
            }
        }

        $categoryScores[$index] = $bestCategoryScore;
    }

    if (count($categoryScores) === 0) {
        return "Maaf Admin, belum ada pengetahuan yang dapat digunakan.";
    }

    // Urutkan skor dari tertinggi ke terendah
    arsort($categoryScores);

    $indexes = array_keys($categoryScores);

    $bestIndex = $indexes[0];
    $bestScore = $categoryScores[$bestIndex];

    $secondBestScore = isset($indexes[1])
        ? $categoryScores[$indexes[1]]
        : 0;

    // PRIORITAS 3: Hindari jawaban yang tidak meyakinkan
    $minimumScore = 55;
    $minimumDifference = 8;

    if (
        $bestScore < $minimumScore ||
        ($bestScore - $secondBestScore) < $minimumDifference
    ) {
        return random_response([
            "Maaf Admin, saya belum memahami pertanyaan tersebut. Coba gunakan kalimat yang lebih jelas.",
            "Pertanyaan tersebut belum saya kenali. Saya dapat membantu menjelaskan fitur pengelolaan rental mobil RodaRent.",
            "Maaf Admin, informasi tersebut belum tersedia dalam pengetahuan saya."
        ]);
    }

    return random_response(
        $qna[$bestIndex]["response"] ?? []
    );
}
