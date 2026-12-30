#pragma once

#include <QList>
#include <QObject>
#include <QUrl>

class FilePicker : public QObject {
    Q_OBJECT

public:
    explicit FilePicker(QObject *parent = nullptr) : QObject(parent) {}
    virtual ~FilePicker() = default;

    virtual void openVideo() = 0;
    // Formats and quality are picked in the app; the save dialog only picks
    // the destination. gif picks the matching file filter.
    virtual void exportVideo(const QUrl &suggestedUrl, bool gif) = 0;

signals:
    void openSelected(const QUrl &url);
    void exportSelected(const QUrl &url);
    void failed(const QString &message);
};
