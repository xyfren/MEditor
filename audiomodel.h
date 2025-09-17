#ifndef AUDIOMODEL_H
#define AUDIOMODEL_H

#include <QObject>
#include <QMap>
#include <QVarLengthArray>
#include <QMediaPlayer>
#include <QAudioDecoder>
#include <QAudioSink>
#include <QBuffer>
#include <QIODevice>
#include <QVector>
#include <QtQmlIntegration/qqmlintegration.h>
#include <QThread>
#include <ISaveStrategy.h>
#include <QtQml/qqml.h>
#include <interpolator.h>

class AudioModel : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString filePath READ filePath WRITE setFilePath NOTIFY filePathChanged)
    Q_PROPERTY(QMap<qint64,QVarLengthArray<float,8>> waveform READ waveform NOTIFY waveformChanged)

    Q_PROPERTY(bool isPlaying READ isPlaying NOTIFY isPlayingChanged)
    Q_PROPERTY(int playbackState READ playbackState NOTIFY playbackStateChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)

    QML_ELEMENT
public:
    explicit AudioModel(QObject *parent = nullptr);

//INVOKABLE
    Q_INVOKABLE void play();
    Q_INVOKABLE void pause();
    Q_INVOKABLE void stop();

    Q_INVOKABLE float getAmplitudePoint(qint64 time,short ch);

    Q_INVOKABLE void handleSliderMoved(qint64 sliderValue);

    Q_INVOKABLE bool saveAudio(qint64 startPosition,qint64 endPosition, QString path,QString fileFormat);

    Q_INVOKABLE bool cutAudio(qint64 startPosition,qint64 endPosition);

    Q_INVOKABLE void closeFile();


//READ

    QString filePath() const;
    bool isPlaying() const;
    QMap<qint64,QVarLengthArray<float,8>> waveform() const;

    int playbackState() const;
    qint64 position() const;

//WRITE
    void setFilePath(const QString &path);

signals:

//NOTIFY
    void filePathChanged();
    void waveformChanged(qint64 duration, qint64 samples, short channels);

    void isPlayingChanged(bool playing);
    void playbackStateChanged(int playbackState);
    void positionChanged(qint64 position);

private slots:
    void handleBufferReady();
    void handleFinished();
    void handleError(QAudioDecoder::Error error);

    // void handlePosition(bool playing);
// MY CLASS EMITTERS
    void handlePlaying(bool playing);
    void handlePlaybackState(int playbackState);
    void handlePosition(qint64 position);

private:

    void extractWaveform();
    void initInterpolator();
    void decodeAudio();

    void setSaveStrategy(QString& format);

    std::vector<float> getSelectionAudio(qint64 startPosition,qint64 endPosition);

    std::unique_ptr<ISaveStrategy> saveStrategy;
//DECLARATION
    QAudioDecoder m_decoder;
    QMediaPlayer m_player;
    // Interpolator m_interpolator;

    QAudioBuffer m_buffer;
    QAudioFormat m_format;
    qint64 m_duration;
    QString m_filePath;
    QMap<qint64,QVarLengthArray<float,8>> m_waveform;
    QMap<short,std::vector<float>> m_data;
    QVarLengthArray<Interpolator,8> m_interpolators;
};

#endif // AUDIOMODEL_H
