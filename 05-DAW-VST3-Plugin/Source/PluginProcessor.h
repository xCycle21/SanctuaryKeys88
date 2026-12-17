#pragma once

#include <juce_audio_processors/juce_audio_processors.h>
#include <juce_dsp/juce_dsp.h>
#include <atomic>

class SanctuaryKeys88FXAudioProcessor final : public juce::AudioProcessor
{
public:
    SanctuaryKeys88FXAudioProcessor();
    ~SanctuaryKeys88FXAudioProcessor() override;

    void prepareToPlay (double sampleRate, int samplesPerBlock) override;
    void releaseResources() override;

    bool isBusesLayoutSupported (const BusesLayout& layouts) const override;
    void processBlock (juce::AudioBuffer<float>&, juce::MidiBuffer&) override;

    juce::AudioProcessorEditor* createEditor() override;
    bool hasEditor() const override { return true; }

    const juce::String getName() const override { return JucePlugin_Name; }

    bool acceptsMidi() const override { return true; }
    bool producesMidi() const override { return false; }
    bool isMidiEffect() const override { return false; }
    double getTailLengthSeconds() const override { return 4.0; }

    int getNumPrograms() override { return 1; }
    int getCurrentProgram() override { return 0; }
    void setCurrentProgram (int) override {}
    const juce::String getProgramName (int) override { return {}; }
    void changeProgramName (int, const juce::String&) override {}

    void getStateInformation (juce::MemoryBlock& destData) override;
    void setStateInformation (const void* data, int sizeInBytes) override;

    void applyWorshipPreset (int presetIndex);
    double getLastHostBpm() const noexcept { return lastHostBpm.load (std::memory_order_relaxed); }

    juce::AudioProcessorValueTreeState apvts;

    static juce::AudioProcessorValueTreeState::ParameterLayout createParameterLayout();

private:
    double currentSampleRate = 48000.0;
    std::atomic<double> lastHostBpm { 76.0 };

    // Master Swell Low-Pass Filter (zero-allocation real-time updates)
    juce::dsp::StateVariableTPTFilter<float> swellFilter;
    juce::SmoothedValue<float, juce::ValueSmoothingTypes::Multiplicative> smoothedSwellHz;

    // 3-Band Worship Console EQ (stereo pairs)
    juce::dsp::IIR::Filter<float> eqLowL, eqLowR;
    juce::dsp::IIR::Filter<float> eqMidL, eqMidR;
    juce::dsp::IIR::Filter<float> eqHighL, eqHighR;
    float lastLowDb = -999.0f, lastMidDb = -999.0f, lastHighDb = -999.0f;

    // Analog Stereo Chorus
    juce::dsp::Chorus<float> chorus;

    // BPM-Synced Stereo Tape Delay
    static constexpr int maxDelaySamples = 240000; // 2.5s @ 96kHz / 5s @ 48kHz
    juce::dsp::DelayLine<float, juce::dsp::DelayLineInterpolationTypes::Linear> delayL { maxDelaySamples };
    juce::dsp::DelayLine<float, juce::dsp::DelayLineInterpolationTypes::Linear> delayR { maxDelaySamples };
    juce::SmoothedValue<float, juce::ValueSmoothingTypes::Linear> smoothedDelaySamples;
    float delayLpStateL = 0.0f;
    float delayLpStateR = 0.0f;

    // Worship Cathedral / Cloud / Plate Reverb
    juce::dsp::Reverb reverb;
    juce::AudioBuffer<float> wetScratchBuffer;
    juce::AudioBuffer<float> dryScratchBuffer;

    // Cached parameter pointers (zero string lookups in processBlock)
    std::atomic<float>* pSwellPct = nullptr;
    std::atomic<float>* pDrivePct = nullptr;
    std::atomic<float>* pEqLowDb = nullptr;
    std::atomic<float>* pEqMidDb = nullptr;
    std::atomic<float>* pEqHighDb = nullptr;
    std::atomic<float>* pChorusMix = nullptr;
    std::atomic<float>* pChorusOn = nullptr;
    std::atomic<float>* pDelayMix = nullptr;
    std::atomic<float>* pDelayFb = nullptr;
    std::atomic<float>* pDelaySubdiv = nullptr;
    std::atomic<float>* pDelayOn = nullptr;
    std::atomic<float>* pManualBpm = nullptr;
    std::atomic<float>* pSyncHostBpm = nullptr;
    std::atomic<float>* pReverbMix = nullptr;
    std::atomic<float>* pReverbSize = nullptr;
    std::atomic<float>* pReverbDamp = nullptr;
    std::atomic<float>* pReverbOn = nullptr;
    std::atomic<float>* pWetOnly = nullptr;
    std::atomic<float>* pMasterVol = nullptr;

    void updateEQCoefficientsIfNeeded (float lowDb, float midDb, float highDb);

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (SanctuaryKeys88FXAudioProcessor)
};
