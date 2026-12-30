{ pkgs, ... }:

let
  mono = {
    "audio.rate" = 48000;
    "audio.position" = [ "MONO" ];
  };

  # Never displace the hardware default or make a virtual node feed itself.
  virtual = {
    "node.virtual" = true;
    "priority.session" = 1;
  };

  limiter = layout: {
    type = "lv2";
    name = "limit";
    plugin = "http://lsp-plug.in/plugins/lv2/limiter_${layout}";
    control = {
      th = 0.89;
      boost = 0;
    };
  };

  microphone = name: description: target: {
    name = "libpipewire-module-filter-chain";
    flags = [ "nofail" ];
    args = {
      "node.description" = description;
      "filter.graph" = {
        nodes = [
          {
            type = "ladspa";
            name = "voice";
            plugin = "${pkgs.hushmic}/lib/ladspa/libdpdfnet_ladspa.so";
            label = "dpdfnet_mono";
          }
          {
            type = "lv2";
            name = "compress";
            plugin = "http://lsp-plug.in/plugins/lv2/compressor_mono";
            control = {
              al = 0.125;
              cr = 2.0;
            };
          }
          (limiter "mono")
        ];
        links = [
          {
            output = "voice:Output";
            input = "compress:in";
          }
          {
            output = "compress:out";
            input = "limit:in";
          }
        ];
        inputs = [ "voice:Input" ];
        outputs = [ "limit:out" ];
      };
      "capture.props" =
        mono
        // {
          "node.name" = "${name}_input";
          "node.passive" = true;
        }
        // target;
      "playback.props" =
        mono
        // virtual
        // {
          "node.name" = name;
          "media.class" = "Audio/Source";
        };
    };
  };
in
{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    extraLv2Packages = [ pkgs.lsp-plugins ];
    extraConfig.pipewire."60-audio-processing"."context.modules" = [
      {
        name = "libpipewire-module-echo-cancel";
        flags = [ "nofail" ];
        args = {
          "monitor.mode" = true;
          "library.name" = "aec/libspa-aec-webrtc";
          "aec.args"."webrtc.noise_suppression" = false;
          "source.props" = virtual // {
            "node.name" = "voice_aec";
            "node.description" = "WebRTC AEC";
          };
          "capture.props"."node.passive" = true;
          "sink.props"."node.passive" = true;
        };
      }
      (microphone "voice_headphones" "Voice · Headphones" { })
      (microphone "voice_speakers" "Voice · Speakers" {
        "target.object" = "voice_aec";
        "node.dont-fallback" = true;
      })
      {
        name = "libpipewire-module-filter-chain";
        flags = [ "nofail" ];
        args = {
          "node.description" = "Stereo · Limiter";
          "filter.graph".nodes = [ (limiter "stereo") ];
          "capture.props" = virtual // {
            "node.name" = "limited_stereo";
            "media.class" = "Audio/Sink";
            "audio.position" = [
              "FL"
              "FR"
            ];
          };
          "playback.props" = {
            "node.name" = "limited_stereo_output";
            "node.passive" = true;
            "audio.position" = [
              "FL"
              "FR"
            ];
          };
        };
      }
    ];
  };
}
