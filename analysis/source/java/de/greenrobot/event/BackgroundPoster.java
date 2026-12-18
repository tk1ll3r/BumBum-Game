package de.greenrobot.event;

import android.util.Log;
import khandroid.ext.apache.http.impl.client.cache.CacheConfig;

/* JADX INFO: loaded from: classes.dex */
final class BackgroundPoster implements Runnable {
    private final EventBus eventBus;
    private volatile boolean executorRunning;
    private final PendingPostQueue queue = new PendingPostQueue();

    BackgroundPoster(EventBus eventBus) {
        this.eventBus = eventBus;
    }

    public final void enqueue(Subscription subscription, Object obj) {
        PendingPost pendingPostObtainPendingPost = PendingPost.obtainPendingPost(subscription, obj);
        synchronized (this) {
            this.queue.enqueue(pendingPostObtainPendingPost);
            if (!this.executorRunning) {
                this.executorRunning = true;
                this.eventBus.getExecutorService().execute(this);
            }
        }
    }

    @Override // java.lang.Runnable
    public final void run() {
        while (true) {
            try {
                try {
                    PendingPost pendingPostPoll = this.queue.poll(CacheConfig.DEFAULT_MAX_CACHE_ENTRIES);
                    if (pendingPostPoll == null) {
                        synchronized (this) {
                            try {
                                pendingPostPoll = this.queue.poll();
                                if (pendingPostPoll == null) {
                                    this.executorRunning = false;
                                    this.executorRunning = false;
                                    return;
                                }
                            } catch (Throwable th) {
                                throw th;
                            }
                        }
                    }
                    this.eventBus.invokeSubscriber(pendingPostPoll);
                } catch (InterruptedException e) {
                    Log.w("Event", String.valueOf(Thread.currentThread().getName()) + " was interruppted", e);
                    this.executorRunning = false;
                    return;
                }
            } catch (Throwable th2) {
                this.executorRunning = false;
                throw th2;
            }
        }
    }
}