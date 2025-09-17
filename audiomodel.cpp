#include "AudioModel.h"
#include <QAudioFormat>
#include <QFile>
#include <QBuffer>
#include <QAudioDecoder>
#include <QtMultimedia>
#include <QDebug>
AudioModel::AudioModel(QObject *parent)
    : QObject(parent)
{

    m_player.setAudioOutput(new QAudioOutput(this));



    connect(&m_decoder, &QAudioDecoder::bufferReady, this, &AudioModel::handleBufferReady);
    connect(&m_decoder, &QAudioDecoder::finished, this, &AudioModel::handleFinished);
    connect(&m_decoder, QOverload<QAudioDecoder::Error>::of(&QAudioDecoder::error),this,&AudioModel::handleError);
    //MY SIGNAL EMITTERS
    connect(&m_player, &QMediaPlayer::playingChanged, this, &AudioModel::handlePlaying);
    connect(&m_player, &QMediaPlayer::playbackStateChanged, this, &AudioModel::handlePlaybackState);
    connect(&m_player, &QMediaPlayer::positionChanged, this, &AudioModel::handlePosition);


}
//INVOKABLE
float AudioModel::getAmplitudePoint(qint64 time,short ch){
    if (!m_waveform.empty() and ch < m_format.channelCount()){
        // return m_waveform.lowerBound(time).value()[ch];
        return m_interpolators[ch].interpolateAtTime(time);
    }

    return 0;
}

void AudioModel::handleSliderMoved(qint64 sliderValue){
    m_player.setPosition(sliderValue);

}


bool AudioModel::saveAudio(qint64 startPosition,qint64 endPosition, QString path,QString fileFormat) {
    setSaveStrategy(fileFormat);

    std::vector<float> audioData = getSelectionAudio(startPosition,endPosition);
    qWarning() << "Path " << path;
    if (!saveStrategy){
        qWarning() << "saveStrategyErr";
        return false;
    }

    saveStrategy->setFormat(m_format);

    if (!saveStrategy->createFile(path)){
        qWarning() << "createFileErr";
        return false;
    }

    if (!saveStrategy->fillHeader(audioData.size()*sizeof(float))){
        qWarning() << "fillHeaderErr";
        return false;
    }

    if (!saveStrategy->fillData(audioData)){
        qWarning() << "fillDataErr";
        return false;
    }

    saveStrategy->closeFile();
    qWarning() << "Success";
    return true;
}

bool AudioModel::cutAudio(qint64 startPosition,qint64 endPosition){
    // qWarning() << "startPos " << startPosition*1000;
    // qWarning() << "endPos " << endPosition*1000;

    // auto itStart = m_waveform.lowerBound(startPosition*1000);
    // auto itEnd = m_waveform.upperBound(endPosition*1000);

    // if (itStart == m_waveform.end() || itStart.key() > endPosition*1000) {
    //     return false; // Пустой вектор, если нет данных в диапазоне
    // }

    // qint64 sampleCount = std::distance(itStart, itEnd);

    // auto itShift = itEnd++;
    // qint64 shiftSamples = 0;
    // while (itShift != m_waveform.end() and shiftSamples <= sampleCount){
    //     itStart.value() = itShift.value();
    //     m_waveform.erase(itShift);

    //     itStart++;
    //     itShift++;
    //     shiftSamples++;
    // }

    return true;
}


void AudioModel::play() {
    if (!m_filePath.isEmpty()) {
        m_player.play();
    }
}

void AudioModel::stop() {
    m_player.stop();
}

void AudioModel::pause(){
    m_player.pause();
}

//READ
QString AudioModel::filePath() const {
    return m_filePath;
}

QMap<qint64,QVarLengthArray<float,8>> AudioModel::waveform() const {
    return m_waveform;
}

bool AudioModel::isPlaying() const {
    return m_player.playbackState() == QMediaPlayer::PlayingState;
}

int AudioModel::playbackState() const{
    return m_player.playbackState();
}

qint64 AudioModel::position() const{
    return m_player.position();;
}

//WRITE

void AudioModel::setFilePath(const QString &path) {
    if (m_filePath != path) {
        qWarning() << "set func";
        m_filePath = path;
        emit filePathChanged();
        m_player.setSource(m_filePath);
        decodeAudio();
    }
}

// HANDLERS
void AudioModel::handleError(QAudioDecoder::Error error) {
    switch(error) {
    case QAudioDecoder::NoError:
        // qWarning() << "No Error";
        break;
    case QAudioDecoder::ResourceError:
        qCritical() << "Resource error:" << m_decoder.errorString();
        break;
    case QAudioDecoder::FormatError:
        qCritical() << "Format not supported:" << m_decoder.errorString();
        break;
    case QAudioDecoder::AccessDeniedError:
        qCritical() << "Access denied:" << m_decoder.errorString();
        break;
    case QAudioDecoder::NotSupportedError:
        qCritical() << "Not Supported:" << m_decoder.errorString();
        break;
    }
}

void AudioModel::handleBufferReady(){
    // qWarning() << "Buffer is Ready!!";
    extractWaveform();
}

void AudioModel::handleFinished(){
    qWarning() << "Decode is over";


    qWarning() << "sampleFormat " << m_format.sampleFormat();
    qWarning() << "sampleRate " << m_format.sampleRate();
    qWarning() << "channelCount " << m_format.channelCount();
    qWarning() << "bytesPerSample " << m_format.bytesPerSample();
    qWarning() << "duration " << m_duration;
    qWarning() << "samples(real) " << m_waveform.size();
    qWarning() << "samples(comp) " << (m_format.sampleRate()/1000)*m_duration;
    qWarning() << "interpolation";
    initInterpolator();
    emit waveformChanged(m_duration,m_waveform.size(),m_format.channelCount());
}





// MY SIGNAL EMITTERS

void AudioModel::handlePlaying(bool playing){
    emit isPlayingChanged(playing);
}

void AudioModel::handlePlaybackState(int playbackState){
    emit playbackStateChanged(playbackState);
}

void AudioModel::handlePosition(qint64 position){
    emit positionChanged(position);
}


// PRIVATE METHODS

void AudioModel::closeFile(){
    // Interpolator m_interpolator;

    // // m_buffer.detach();
    // m_duration = 0;
    // m_filePath.clear();
    // m_waveform.clear();c
    // m_data.clear();
    // m_interpolators.clear();

}

void AudioModel::initInterpolator(){
    // double start = 0.0;
    // double step = 1.0;
    m_interpolators.resize(m_format.channelCount());
    for (int ch = 0; ch < m_format.channelCount(); ch++){
        m_interpolators[ch].initialize(m_data[ch],m_format.sampleRate(),0);
    }

    qWarning() << m_interpolators[0].interpolateAtTime(139709);
    qWarning() << m_interpolators[0].interpolateAtTime(139929);
    qWarning() << m_interpolators[0].interpolateAtTime(140149);
    qWarning() << m_interpolators[0].interpolateAtTime(141012);
    qWarning() << m_interpolators[0].interpolateAtTime(100);
    qWarning() << m_interpolators[0].interpolateAtTime(1000);
    qWarning() << m_interpolators[0].interpolateAtTime(10000);
    qWarning() << m_interpolators[0].interpolateAtTime(6600000);
}

void AudioModel::decodeAudio() {
    m_waveform.clear();

    if (m_filePath.isEmpty()) return;

    // Настраиваем декодер
    m_decoder.stop();
    m_decoder.setSource(QUrl::fromLocalFile(m_filePath));

    // Запускаем декодирование
    qWarning() << "Decoding started";
    m_decoder.start();

}

void AudioModel::extractWaveform(){
    m_buffer = m_decoder.read();
    if (m_decoder.position() == 0){
        m_format = m_buffer.format();
        m_duration = m_decoder.duration();
        // qWarning() << "sampleFormat " << m_format.sampleFormat();
        // qWarning() << "sampleRate " << m_format.sampleRate();
        // qWarning() << "channelCount " << m_format.channelCount();
        // qWarning() << "bytesPerSample " << m_format.bytesPerSample();
        // qWarning() << "duration " << m_decoder.duration();
    }
    // qWarning() << "Num of Samples " << m_buffer.sampleCount();
    // qWarning() << "Duration " << m_buffer.duration();
    // qWarning() << "Dec Position " << m_decoder.position();
    // qWarning() << "Start Time " << m_buffer.startTime();

    float *data = m_buffer.data<float>();
    qint64 time;
    short chCount = m_format.channelCount();
    // qWarning() << chCount;
    for (int i = 0;i < m_buffer.sampleCount();i+=chCount){
        time = m_buffer.startTime()+(m_buffer.duration() / m_buffer.sampleCount()) * i;
        QVarLengthArray<float, 8>& channelData = m_waveform[time];
        if (channelData.size() != chCount) {
            channelData.resize(chCount);
        }
        for (short ch = 0; ch < chCount; ++ch){
            m_data[ch].push_back(data[i+ch]);
            channelData[ch] = data[i+ch];
            // qWarning() << time <<  m_data[ch].back() << " " << m_waveform[time][ch] << " " <<  data[i+ch];
        }
    }
}

void AudioModel::setSaveStrategy(QString &format) {

    if(format == "mp3"){
        saveStrategy = std::make_unique<SaveAsMP3>();
    }
    else{
        saveStrategy = std::make_unique<SaveAsWAV>();
    }

}


std::vector<float> AudioModel::getSelectionAudio(qint64 startPosition,qint64 endPosition){
    std::vector<float> audioData;
    qWarning() << "startPos " << startPosition*1000;
    qWarning() << "endPos " << endPosition*1000;
    auto itStart = m_waveform.lowerBound(startPosition*1000);
    auto itEnd = m_waveform.upperBound(endPosition*1000);

    if (itStart == m_waveform.end() || itStart.key() > endPosition*1000) {
        return audioData; // Пустой вектор, если нет данных в диапазоне
    }

    // Резервируем память для оптимизации
    qint64 sampleCount = std::distance(itStart, itEnd);
    qWarning() << "samples " << sampleCount;
    short channelCount = m_format.channelCount();
    qWarning() << "chs " << channelCount;
    audioData.reserve(sampleCount);

    // Преобразуем float значения в байты
    for (auto it = itStart; it != itEnd; ++it) {
        for (short i = 0;i < channelCount;++i){
            float amplitude = it.value()[i];
            audioData.push_back(amplitude);
            // const char* bytePtr = reinterpret_cast<const char*>(&amplitude);

            // // Добавляем байты float значения в вектор
            // for (size_t i = 0; i < sizeof(float); ++i) {
            //     audioData.push_back(bytePtr[i]);
            // }
        }
    }
    qWarning() << audioData.size();
    return audioData;
}
