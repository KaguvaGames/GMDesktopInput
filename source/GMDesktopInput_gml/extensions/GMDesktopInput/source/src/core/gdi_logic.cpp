// The parts that only calculate: the rhythm of key presses, and the edges of windows to stand on.
#include "gdi_core.h"

#include <algorithm>
#include <cmath>
#include <unordered_map>

namespace gdi {

// ------------------------------------------------------------------------------------------------ rhythm

void Rhythm::start(double pause_ms) {
    pause_ = pause_ms;
    reset();
}

void Rhythm::reset() {
    times_.clear();
    last_ = -1;
    first_ = sum_ = sum2_ = 0;
    count_ = total_ = 0;
}

static double steadiness(double n, double sum, double sum2) {
    if (n < 3 || sum <= 0) return 0;
    const double mean = sum / n, var = std::max(0.0, sum2 / n - mean * mean);
    return std::clamp(1 - std::sqrt(var) / mean, 0.0, 1.0);
}

double Rhythm::speed(double now) const {
    if (times_.size() < 2) return 0;
    // the keys of the last two seconds, at least two of them
    size_t from = times_.size() - 2;
    while (from > 0 && times_.back() - times_[from - 1] <= 2000) from--;
    const double n = (double)(times_.size() - 1 - from), span = times_.back() - times_[from], gap = span / n;
    // when the next key is late, the waiting counts too: the speed falls as soon as the keys stop
    const double late = std::max(0.0, now - times_.back() - gap);
    return span + late <= 0 ? 0 : n * 1000 / (span + late);
}

double Rhythm::steady() const {
    double sum = 0, sum2 = 0;
    for (size_t i = 1; i < times_.size(); i++) {
        const double g = times_[i] - times_[i - 1];
        sum += g;
        sum2 += g * g;
    }
    return steadiness((double)times_.size() - 1, sum, sum2);
}

void Rhythm::end(std::vector<TypingEvent>& out) {
    if (count_ >= 3) {
        TypingEvent e;
        e.type = 2;
        e.count = count_;
        e.duration_ms = last_ - first_;
        e.kps = e.duration_ms > 0 ? (count_ - 1) * 1000 / e.duration_ms : 0;
        e.steadiness = steadiness(count_ - 1, sum_, sum2_);
        out.push_back(e);
    }
    times_.clear();
    count_ = 0;
    sum_ = sum2_ = 0;
}

void Rhythm::key(double t, std::vector<TypingEvent>& out) {
    if (last_ >= 0 && t < last_) t = last_;
    if (count_ > 0 && t - last_ > pause_) end(out);
    const double gap = count_ > 0 ? t - last_ : 0;
    if (count_ == 0) first_ = t;
    count_++;
    total_++;
    sum_ += gap;
    sum2_ += gap * gap;
    last_ = t;
    times_.push_back(t);
    if ((int)times_.size() > Keep) times_.erase(times_.begin());
    TypingEvent e;
    e.gap_ms = gap;
    e.count = count_;
    e.duration_ms = t - first_;
    e.kps = speed(t);
    e.steadiness = steady();
    out.push_back(e);
    if (count_ == 3) {
        e.type = 1;
        out.push_back(e);
    }
}

void Rhythm::tick(double now, std::vector<TypingEvent>& out) {
    if (count_ > 0 && now - last_ > pause_) end(out);
}

TypingState Rhythm::state(double now) const {
    TypingState s;
    s.total = total_;
    s.since_last = last_ < 0 ? -1 : std::max(0.0, now - last_);
    if (count_ == 0 || now - last_ > pause_) return s;
    s.burst_count = count_;
    s.in_burst = count_ >= 3;
    s.burst_ms = std::max(0.0, now - first_);
    s.kps = speed(now);
    s.steadiness = steady();
    return s;
}

// ------------------------------------------------------------------------------------------------ windows

std::vector<Platform> platforms(const std::vector<Window>& list, double min_width, bool with_game) {
    std::vector<Platform> out;
    std::vector<std::pair<double, double>> parts, next;
    for (size_t i = 0; i < list.size(); i++) {
        const Window& w = list[i];
        if (w.game && !with_game) continue;
        parts.assign(1, {w.x, w.x + w.w});
        for (size_t k = 0; k < i && !parts.empty(); k++) {
            const Window& f = list[k];
            if ((f.game && !with_game) || w.y < f.y || w.y >= f.y + f.h) continue;
            next.clear();
            for (const auto& p : parts) {
                if (f.x + f.w <= p.first || f.x >= p.second) {
                    next.push_back(p);
                    continue;
                }
                if (f.x > p.first) next.push_back({p.first, f.x});
                if (f.x + f.w < p.second) next.push_back({f.x + f.w, p.second});
            }
            parts.swap(next);
        }
        for (const auto& p : parts)
            if (p.second - p.first >= std::max(min_width, 1.0)) out.push_back({w.id, p.first, w.y, p.second - p.first});
    }
    std::stable_sort(out.begin(), out.end(), [](const Platform& a, const Platform& b) { return a.y != b.y ? a.y < b.y : a.x < b.x; });
    return out;
}

bool compare(const std::vector<Window>& before, const std::vector<Window>& now, WindowsEvent& out) {
    std::unordered_map<double, size_t> was, is;
    for (size_t i = 0; i < before.size(); i++) was[before[i].id] = i;
    for (size_t i = 0; i < now.size(); i++) is[now[i].id] = i;
    size_t deepest = 0;
    for (const Window& w : now) {
        const auto it = was.find(w.id);
        if (it == was.end()) {
            out.added.push_back(w.id);
            continue;
        }
        const Window& b = before[it->second];
        if (b.x != w.x || b.y != w.y || b.w != w.w || b.h != w.h) out.moved.push_back(w.id);
        // the windows that stayed must come in the same order as before
        if (it->second < deepest) out.order_changed = true;
        deepest = std::max(deepest, it->second);
    }
    for (const Window& w : before)
        if (!is.count(w.id)) out.removed.push_back(w.id);
    return out.order_changed || !out.added.empty() || !out.removed.empty() || !out.moved.empty();
}

}  // namespace gdi
