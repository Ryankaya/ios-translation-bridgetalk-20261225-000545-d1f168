import AVFoundation

protocol SpeechSynthesizing {
    func speak(_ text: String, in language: AppLanguage)
    func stop()
}

final class SpeechService: SpeechSynthesizing {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String, in language: AppLanguage) {
        stop()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language.speechTag)
            ?? AVSpeechSynthesisVoice(language: language.language.languageCode?.identifier ?? language.id)
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }
}
