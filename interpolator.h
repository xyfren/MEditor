#ifndef INTERPOLATOR_H
#define INTERPOLATOR_H
#include <iostream>
#include <vector>
#include <cmath>
#include <memory>
#include <boost/math/interpolators/cardinal_cubic_b_spline.hpp>
#include <boost/math/interpolators/barycentric_rational.hpp>
class Interpolator
{
    std::unique_ptr<boost::math::interpolators::cardinal_cubic_b_spline<float>> spline;
    // std::unique_ptr<boost::math::interpolators::barycentric_rational<float>> barycentric_interpolator;
    std::vector<float> audio_data;
    double sample_rate; // в Hz
    uint64_t start_time_us; // начальное время в микросекундах
    size_t total_samples;

    static constexpr double US_TO_SECONDS = 1e-6;
    static constexpr double SECONDS_TO_US = 1e6;

public:
    Interpolator() : sample_rate(44100.0), start_time_us(0), total_samples(0) {}

    // Инициализация с временем в микросекундах
    void initialize(const std::vector<float>& data, double sr, uint64_t start_time_microseconds = 0) {
        audio_data = data;
        sample_rate = sr;
        start_time_us = start_time_microseconds;
        total_samples = data.size();

        // Создаем сплайн по индексам семплов (целые числа)
        spline = std::make_unique<
            boost::math::interpolators::cardinal_cubic_b_spline<float>>(
            audio_data.data(),
            total_samples,
            0.0,    // начальный индекс
            1.0     // шаг = 1 семпл
            );

        std::cout << "Initialized: " << total_samples << " samples, "
                  << sample_rate << " Hz, start: " << start_time_us << " μs\n";
    }

    // Преобразование микросекунд в индекс семпла
    double microsecondsToIndex(uint64_t time_us) const {
        if (time_us < start_time_us) {
            return -1.0; // до начала данных
        }

        // Время относительно начала в секундах
        double relative_time_sec = (time_us - start_time_us) * US_TO_SECONDS;

        // Индекс семпла (может быть дробным)
        return relative_time_sec * sample_rate;
    }

    // Преобразование индекса в микросекунды
    uint64_t indexToMicroseconds(double sample_index) const {
        double time_sec = sample_index / sample_rate;
        return start_time_us + static_cast<uint64_t>(time_sec * SECONDS_TO_US);
    }

    // Интерполяция в конкретное время (микросекунды)
    float interpolateAtTime(uint64_t time_microseconds) const {
        if (!spline) {
            throw std::runtime_error("Interpolator not initialized");
        }

        double sample_index = microsecondsToIndex(time_microseconds);

        if (sample_index < 0) {
            return 0.0; // до начала данных
        }
        if (sample_index >= total_samples - 1) {
            return 0.0; // после конца данных
        }

        return (*spline)(sample_index);
    }

    // Интерполяция по индексу семпла (дробный индекс)
    float interpolateAtIndex(double sample_index) const {
        if (!spline) {
            throw std::runtime_error("Interpolator not initialized");
        }

        if (sample_index < 0 || sample_index >= total_samples - 1) {
            return 0.0;
        }

        return (*spline)(sample_index);
    }
};
#endif // INTERPOLATOR_H
