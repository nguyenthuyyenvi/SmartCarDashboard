#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "src/CarInfoModel.h"
#include "src/CarDataReceiver.h"
#include "musicplayer.h"
#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include "WeatherManager.h"
#include <QDebug>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    qmlRegisterType<MusicPlayer>("MusicPlayerlib", 1, 0, "MusicPlayer");

    QQmlApplicationEngine engine;

    // --- 1. Khởi tạo dữ liệu Xe ---
    auto *carInfo = new CarInfoModel(&app);
    carInfo->setVehicleName("Vinfast");
    carInfo->setSpeed(0);
    carInfo->setRange(204);
    carInfo->setAverage(128.0);
    carInfo->setCapacity(35.5);
    carInfo->setImageSource("qrc:/qt/qml/SmartCarDashboard/asset/images/car_left.png");

    // Đăng ký CarInfo vào QML
    engine.rootContext()->setContextProperty("CarInfo", carInfo);

    // --- 2. Khởi tạo WeatherManager (QUAN TRỌNG: PHẢI TRƯỚC KHI LOAD ENGINE) ---
    WeatherManager weatherMgr;
    // Đăng ký weatherManager vào QML (Lưu ý: dùng chữ "w" thường để khớp với file QML)
    engine.rootContext()->setContextProperty("weatherManager", &weatherMgr);

    // --- 3. Kết nối Car Simulator ---
    auto *dataReceiver = new CarDataReceiver(carInfo, &app);
    dataReceiver->connectToSimulator();

    // --- 4. Cấu hình và Load Engine ---
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.addImportPath("qrc:/qml");

    // Load file Main QML cuối cùng sau khi tất cả ContextProperty đã sẵn sàng
    engine.loadFromModule("SmartCarDashboard", "Main");

    // In thử kiểm tra (Lưu ý: lúc này weatherCode có thể vẫn là 0 vì API chưa phản hồi xong)
    qDebug() << "Weather Manager initialized.";

    return app.exec();
}