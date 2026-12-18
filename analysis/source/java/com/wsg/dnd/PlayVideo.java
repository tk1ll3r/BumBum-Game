package com.wsg.dnd;

import android.content.res.AssetFileDescriptor;
import android.util.Log;
import android.view.ViewGroup;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public class PlayVideo implements VideoView.OnFinishListener {
    VideoView videoView;
    private static PlayVideo pv = null;
    private static dnd instance = null;
    ViewGroup viewgroup = null;
    boolean isvideofinished = false;

    public static PlayVideo shareInstance() {
        if (pv == null) {
            pv = new PlayVideo();
        }
        return pv;
    }

    public void ShowVideo(String name) {
        if (instance != null) {
            Log.i("", "name=" + name);
            this.videoView = new VideoView(instance);
            this.videoView.setOnFinishListener(this);
            this.viewgroup = (ViewGroup) instance.getWindow().getDecorView();
            try {
                AssetFileDescriptor afd = instance.getAssets().openFd(name);
                this.videoView.setVideo(afd);
            } catch (IOException e) {
                e.printStackTrace();
            }
            this.viewgroup.addView(this.videoView);
            this.videoView.setZOrderMediaOverlay(true);
        }
    }

    public static void playVideo(final String name) {
        if (instance != null) {
            instance.runOnUiThread(new Runnable() { // from class: com.wsg.dnd.PlayVideo.1
                @Override // java.lang.Runnable
                public void run() {
                    PlayVideo.shareInstance().ShowVideo(name);
                }
            });
        }
    }

    public static boolean isVideoFinished() {
        return shareInstance().isvideofinished;
    }

    public static void skipVideo() {
        shareInstance().videoView.stop();
    }

    @Override // com.wsg.dnd.VideoView.OnFinishListener
    public void onVideoFinish() {
        if (this.videoView != null && this.viewgroup != null) {
            this.viewgroup.removeView(this.videoView);
            this.videoView = null;
            this.isvideofinished = true;
        }
    }

    public boolean videoViewIsNull() {
        return this.videoView == null;
    }

    public static void SetActivity(dnd ptActivity) {
        instance = ptActivity;
    }
}