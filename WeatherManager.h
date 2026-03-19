#ifndef WEATHERMANAGER_H
#define WEATHERMANAGER_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>

class WeatherManager : public QObject {
    Q_OBJECT
    // Thêm Q_PROPERTY để QML có thể đọc được weatherCode
    Q_PROPERTY(double temperature READ temperature NOTIFY weatherChanged)
    Q_PROPERTY(int weatherCode READ weatherCode NOTIFY weatherChanged)

public:
    explicit WeatherManager(QObject *parent = nullptr)
        : QObject(parent), m_temperature(0.0), m_weatherCode(0) {}

    Q_INVOKABLE void updateWeather(double lat, double lon) {
        // Link API lấy weather_code hiện tại
        QString url = QString("https://api.open-meteo.com/v1/forecast?latitude=%1&longitude=%2&current_weather=true").arg(lat).arg(lon);

        QNetworkReply *reply = manager.get(QNetworkRequest(QUrl(url)));

        connect(reply, &QNetworkReply::finished, [this, reply]() {
            if (reply->error() == QNetworkReply::NoError) {
                QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
                QJsonObject currentWeather = doc.object()["current_weather"].toObject();

                // Đọc nhiệt độ
                m_temperature = currentWeather["temperature"].toDouble();

                // Đọc weather_code (Đây là thứ bạn cần)
                m_weatherCode = currentWeather["weathercode"].toInt();

                // Phát tín hiệu thông báo cho QML cập nhật lại cả 2
                emit weatherChanged();
            }
            reply->deleteLater();
        });
    }

    double temperature() const { return m_temperature; }
    int weatherCode() const { return m_weatherCode; }

signals:
    void weatherChanged(); // Tín hiệu dùng chung cho cả temp và code

private:
    QNetworkAccessManager manager;
    double m_temperature;
    int m_weatherCode;
};


#endif // WEATHERMANAGER_H
