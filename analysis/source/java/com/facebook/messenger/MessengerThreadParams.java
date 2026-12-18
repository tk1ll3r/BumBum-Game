package com.facebook.messenger;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class MessengerThreadParams {
    public final String metadata;
    public final Origin origin;
    public final List<String> participants;
    public final String threadToken;

    public enum Origin {
        REPLY_FLOW,
        COMPOSE_FLOW,
        UNKNOWN;

        /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
        public static Origin[] valuesCustom() {
            Origin[] originArrValuesCustom = values();
            int length = originArrValuesCustom.length;
            Origin[] originArr = new Origin[length];
            System.arraycopy(originArrValuesCustom, 0, originArr, 0, length);
            return originArr;
        }
    }

    public MessengerThreadParams(Origin origin, String threadToken, String metadata, List<String> participants) {
        this.threadToken = threadToken;
        this.metadata = metadata;
        this.participants = participants;
        this.origin = origin;
    }
}