#ifndef ISAVESTRATEGY_H
#define ISAVESTRATEGY_H
#include <QFile>
#include <QDebug>
#include <QDataStream>
#include <QAudioFormat>
#include <lame.h>
#include <vector>


class ISaveStrategy{
protected:
     QAudioFormat format;
public:
    virtual ~ISaveStrategy() = default;
    virtual void setFormat(const QAudioFormat& format) = 0;
    virtual bool createFile(const QString& filename) = 0;
    virtual bool fillHeader(quint32 dataSize) = 0;
    virtual bool fillData(const std::vector<float>& audioData) = 0;
    virtual void closeFile() = 0;

};

class SaveAsWAV: public ISaveStrategy{
private:
    QFile file;
    QDataStream stream;

    // Структура WAV заголовка
#pragma pack(push, 1)
    struct WavHeader {
        // RIFF заголовок
        char riff[4] = {'R','I','F','F'};
        quint32 fileSize = 0;
        char wave[4] = {'W','A','V','E'};

        // Форматный чанк
        char fmt[4] = {'f','m','t',' '};
        quint32 fmtSize = 16;
        quint16 audioFormat = 1; // PCM = 1
        quint16 numChannels = 1;
        quint32 sampleRate = 44100;
        quint32 byteRate = 0;
        quint16 blockAlign = 0;
        quint16 bitsPerSample = 16;

        // Чанк данных
        char data[4] = {'d','a','t','a'};
        qint32 dataSize = 0;
    };
#pragma pack(pop)

public:
    SaveAsWAV() : stream(&file) {
        stream.setByteOrder(QDataStream::LittleEndian);
    }

    void setFormat(const QAudioFormat& format) override{
        this->format = format;
    }

    bool createFile(const QString& filename) override {
        file.setFileName(filename);
        return file.open(QIODevice::WriteOnly);
    }

    bool fillHeader(quint32 dataSize) override {
        if (!file.isOpen()) return false;

        WavHeader header;

        header.audioFormat = 3;
        // Заполняем параметры из QAudioFormat
        header.numChannels = format.channelCount();
        header.sampleRate = format.sampleRate();
        header.bitsPerSample = format.bytesPerSample() *8;

        // Рассчитываем производные параметры
        header.byteRate = (header.sampleRate * header.numChannels * header.bitsPerSample) / 8;
        header.blockAlign = header.numChannels * header.bitsPerSample / 8;
        header.dataSize = dataSize;

        header.fileSize = sizeof(WavHeader) - 8 + dataSize; // -8 потому что riff и wave не входят в размер

        // Пишем заголовок в файл
        stream.writeRawData(header.riff, 4);
        stream << header.fileSize;
        stream.writeRawData(header.wave, 4);

        stream.writeRawData(header.fmt, 4);
        stream << header.fmtSize;
        stream << header.audioFormat;
        stream << header.numChannels;
        stream << header.sampleRate;
        stream << header.byteRate;
        stream << header.blockAlign;
        stream << header.bitsPerSample;

        stream.writeRawData(header.data, 4);
        stream << header.dataSize;

        return stream.status() == QDataStream::Ok;
    }

    bool fillData(const std::vector<float>& audioData) override {
        if (!file.isOpen()) return false;

        quint64 bytesWritten = stream.writeRawData(reinterpret_cast<const char *>(audioData.data()), audioData.size()*4);
        return bytesWritten == audioData.size()*4;
    }

    void closeFile() override {
        if (file.isOpen()) {
            file.close();
        }
    }

    ~SaveAsWAV() override {
        SaveAsWAV::closeFile();
    }

};

class SaveAsMP3: public ISaveStrategy{
private:
    QFile file;
    QDataStream stream;
    lame_global_flags* lameFlags;


public:
    SaveAsMP3() : stream(&file), lameFlags(nullptr) {}

    void setFormat(const QAudioFormat& format) override{
        this->format = format;
    }

    bool createFile(const QString& filename) override{
        file.setFileName(filename);
        return file.open(QIODevice::WriteOnly);
    }
    bool fillHeader( quint32 dataSize) override{
        if (!file.isOpen()) return false;
        lameFlags = lame_init();
        lame_set_num_channels(lameFlags, format.channelCount());
        lame_set_in_samplerate(lameFlags, format.sampleRate());
        lame_set_brate(lameFlags,  (format.sampleRate() * format.channelCount() * format.bytesPerSample()*8));
        if (format.channelCount() == 1)
            lame_set_mode(lameFlags, MONO);
        else if(format.channelCount() == 2)
            lame_set_mode(lameFlags,STEREO);
        else
            lame_set_mode(lameFlags,MPEG_mode::NOT_SET);
        lame_set_quality(lameFlags, 2);

        if (lame_init_params(lameFlags) < 0) {
            qWarning() << "Ошибка инициализации LAME";
            return false;
        }
        qWarning() << "Header filled successfully";
        return true;
    }
    bool fillData(const std::vector<float>& audioData) override{
        if (!file.isOpen()) return false;
        if (audioData.empty()) return false;
        size_t mp3buf_size = 1.25*audioData.size() + 7200;
        std::vector<unsigned char> mp3buf(mp3buf_size);
        size_t numBytes = 0;
        numBytes = lame_encode_buffer_interleaved_ieee_float(lameFlags,audioData.data(),audioData.size()/format.channelCount(),mp3buf.data(),mp3buf_size);
        if (numBytes < 0){
            qWarning() << "Decode Error " << numBytes;
            return false;
        }
        size_t bytesWritten = stream.writeRawData(reinterpret_cast<const char *>(mp3buf.data()),numBytes);
        if (bytesWritten != numBytes){
            qWarning() << "Differnt between bytesWritten and numBytes";
            return false;
        }
        return true;
    }

    void closeFile() override {
        if (file.isOpen()) {
            file.close();
        }
    }

    ~SaveAsMP3() override {
        SaveAsMP3::closeFile();
    }



};


#endif // ISAVESTRATEGY_H
