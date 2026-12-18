package com.wsg.dnd;

import android.app.Activity;
import android.content.res.AssetFileDescriptor;
import android.media.MediaPlayer;
import android.net.Uri;
import android.util.Log;
import android.view.MotionEvent;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.View;
import java.io.IOException;

/* JADX INFO: loaded from: classes.dex */
public class VideoView extends SurfaceView implements SurfaceHolder.Callback, View.OnTouchListener, MediaPlayer.OnPreparedListener, MediaPlayer.OnErrorListener, MediaPlayer.OnInfoListener, MediaPlayer.OnCompletionListener {
    private static final String TAG = "VideoView";
    private AssetFileDescriptor fd;
    private Activity gameActivity;
    private MediaPlayer mPlayer;
    private OnFinishListener onFinishListener;
    int posttion;
    private Uri resUri;
    private boolean surfaceCreated;

    public interface OnFinishListener {
        void onVideoFinish();
    }

    public VideoView(Activity context) {
        super(context);
        this.mPlayer = null;
        this.gameActivity = context;
        SurfaceHolder holder = getHolder();
        holder.addCallback(this);
        holder.setType(3);
        setOnTouchListener(this);
        if (this.mPlayer != null) {
            this.mPlayer.reset();
            this.mPlayer.release();
            this.mPlayer = null;
        }
        this.mPlayer = new MediaPlayer();
        this.mPlayer.setScreenOnWhilePlaying(true);
        this.mPlayer.setOnPreparedListener(this);
        this.mPlayer.setOnCompletionListener(this);
        this.mPlayer.setOnErrorListener(this);
        this.mPlayer.setOnInfoListener(this);
    }

    public VideoView setOnFinishListener(OnFinishListener onFinishListener) {
        this.onFinishListener = onFinishListener;
        return this;
    }

    public void setVideo(Uri resUri) {
        this.resUri = resUri;
        try {
            this.mPlayer.setDataSource(this.gameActivity, resUri);
        } catch (Exception e) {
        }
    }

    public void setVideo(AssetFileDescriptor fd) {
        this.fd = fd;
        try {
            this.mPlayer.setDataSource(fd.getFileDescriptor(), fd.getStartOffset(), fd.getLength());
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    @Override // android.view.SurfaceHolder.Callback
    public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {
    }

    @Override // android.view.SurfaceHolder.Callback
    public void surfaceCreated(SurfaceHolder holder) {
        Log.i(TAG, "surfaceCreated");
        this.surfaceCreated = true;
        this.mPlayer.setDisplay(holder);
        try {
            this.mPlayer.prepare();
        } catch (Exception e) {
        }
    }

    @Override // android.view.SurfaceHolder.Callback
    public void surfaceDestroyed(SurfaceHolder holder) {
        Log.i(TAG, "surfaceDestroyed");
        this.surfaceCreated = false;
        if (this.mPlayer != null) {
            this.mPlayer.stop();
            this.mPlayer.reset();
        }
    }

    @Override // android.media.MediaPlayer.OnPreparedListener
    public void onPrepared(MediaPlayer player) {
        Log.i(TAG, "onPrepared");
        int wWidth = getWidth();
        int wHeight = getHeight();
        int vWidth = this.mPlayer.getVideoWidth();
        int vHeight = this.mPlayer.getVideoHeight();
        float wRatio = vWidth / wWidth;
        float hRatio = vHeight / wHeight;
        float ratio = Math.max(wRatio, hRatio);
        getHolder().setFixedSize((int) Math.ceil(vWidth / ratio), (int) Math.ceil(vHeight / ratio));
        this.mPlayer.seekTo(this.posttion);
        this.mPlayer.start();
    }

    private void dispose() {
        this.mPlayer.release();
        this.mPlayer = null;
        this.resUri = null;
        if (this.fd != null) {
            try {
                this.fd.close();
            } catch (IOException e) {
                e.printStackTrace();
            }
            this.fd = null;
        }
    }

    @Override // android.media.MediaPlayer.OnCompletionListener
    public void onCompletion(MediaPlayer mp) {
        Log.i(TAG, "onCompletion");
        dispose();
        if (this.onFinishListener != null) {
            this.onFinishListener.onVideoFinish();
        }
    }

    @Override // android.media.MediaPlayer.OnInfoListener
    public boolean onInfo(MediaPlayer mp, int what, int extra) {
        return true;
    }

    @Override // android.media.MediaPlayer.OnErrorListener
    public boolean onError(MediaPlayer mp, int what, int extra) {
        return true;
    }

    @Override // android.view.View.OnTouchListener
    public boolean onTouch(View v, MotionEvent event) {
        event.getAction();
        return true;
    }

    public void stop() {
        this.mPlayer.stop();
        dispose();
        if (this.onFinishListener != null) {
            this.onFinishListener.onVideoFinish();
        }
    }

    public void pause() {
        this.posttion = this.mPlayer.getCurrentPosition();
        this.mPlayer.pause();
    }

    public void resume() {
        if (this.surfaceCreated) {
            this.mPlayer.start();
            return;
        }
        try {
            if (this.resUri != null) {
                this.mPlayer.setDataSource(this.gameActivity, this.resUri);
            } else if (this.fd != null) {
                this.mPlayer.setDataSource(this.fd.getFileDescriptor(), this.fd.getStartOffset(), this.fd.getLength());
            }
        } catch (Exception e) {
        }
    }
}