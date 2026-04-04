#ifndef WEATHERMANAGER_H
#define WEATHERMANAGER_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QVariantList>

class WeatherManager : public QObject {
    Q_OBJECT
    // 1. KHAI BÁO PROPERTY (Để QML có thể nhìn thấy dữ liệu)
    Q_PROPERTY(double temperature READ temperature NOTIFY weatherChanged)
    Q_PROPERTY(int weatherCode READ weatherCode NOTIFY weatherChanged)
    Q_PROPERTY(QVariantList hourlyWeatherCodes READ hourlyWeatherCodes NOTIFY weatherChanged)
    Q_PROPERTY(QVariantList hourlyTemps READ hourlyTemps NOTIFY weatherChanged)

public:
    explicit WeatherManager(QObject *parent = nullptr)
        : QObject(parent), m_temperature(0.0), m_weatherCode(0) {}

    Q_INVOKABLE void updateWeather(double lat, double lon) {
        // 2. CẬP NHẬT LINK API (Phải có &hourly=... và &timezone=...)
        QString url = QString("https://api.open-meteo.com/v1/forecast?latitude=%1&longitude=%2"
                              "&current_weather=true&hourly=temperature_2m,weathercode"
                              "&timezone=Asia/Bangkok")
                          .arg(lat).arg(lon);

        QNetworkReply *reply = manager.get(QNetworkRequest(QUrl(url)));

        connect(reply, &QNetworkReply::finished, [this, reply]() {
            if (reply->error() == QNetworkReply::NoError) {
                QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
                QJsonObject root = doc.object();

                // 3. XỬ LÝ DỮ LIỆU HIỆN TẠI (Current Weather)
                QJsonObject currentWeather = root["current_weather"].toObject();
                m_temperature = currentWeather["temperature"].toDouble();
                m_weatherCode = currentWeather["weathercode"].toInt();

                // 4. XỬ LÝ DỮ LIỆU THEO GIỜ (Hourly Weather)
                QJsonObject hourly = root["hourly"].toObject();
                // Chuyển mảng JSON sang QVariantList để QML đọc được
                m_hourlyWeatherCodes = hourly["weathercode"].toArray().toVariantList();
                m_hourlyTemps = hourly["temperature_2m"].toArray().toVariantList();

                // Phát tín hiệu để QML cập nhật toàn bộ giao diện
                emit weatherChanged();
            }
            reply->deleteLater();
        });
    }

    // Các hàm READ cho Property
    double temperature() const { return m_temperature; }
    int weatherCode() const { return m_weatherCode; }
    QVariantList hourlyWeatherCodes() const { return m_hourlyWeatherCodes; }
    QVariantList hourlyTemps() const { return m_hourlyTemps; }

signals:
    void weatherChanged();

private:
    QNetworkAccessManager manager;
    double m_temperature;
    int m_weatherCode;
    QVariantList m_hourlyWeatherCodes; // Lưu danh sách mã thời tiết 7 ngày (mỗi ngày 24h)
    QVariantList m_hourlyTemps;        // Lưu danh sách nhiệt độ 7 ngày
};

#endif // WEATHERMANAGER_H