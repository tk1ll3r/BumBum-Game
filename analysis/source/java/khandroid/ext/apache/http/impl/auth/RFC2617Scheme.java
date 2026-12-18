package khandroid.ext.apache.http.impl.auth;

import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import khandroid.ext.apache.http.HeaderElement;
import khandroid.ext.apache.http.annotation.NotThreadSafe;
import khandroid.ext.apache.http.auth.ChallengeState;
import khandroid.ext.apache.http.auth.MalformedChallengeException;
import khandroid.ext.apache.http.message.BasicHeaderValueParser;
import khandroid.ext.apache.http.message.HeaderValueParser;
import khandroid.ext.apache.http.message.ParserCursor;
import khandroid.ext.apache.http.util.CharArrayBuffer;

/* JADX INFO: loaded from: classes.dex */
@NotThreadSafe
public abstract class RFC2617Scheme extends AuthSchemeBase {
    private final Map<String, String> params;

    public RFC2617Scheme(ChallengeState challengeState) {
        super(challengeState);
        this.params = new HashMap();
    }

    public RFC2617Scheme() {
        this(null);
    }

    @Override // khandroid.ext.apache.http.impl.auth.AuthSchemeBase
    protected void parseChallenge(CharArrayBuffer buffer, int pos, int len) throws MalformedChallengeException {
        HeaderValueParser parser = BasicHeaderValueParser.DEFAULT;
        ParserCursor cursor = new ParserCursor(pos, buffer.length());
        HeaderElement[] elements = parser.parseElements(buffer, cursor);
        if (elements.length == 0) {
            throw new MalformedChallengeException("Authentication challenge is empty");
        }
        this.params.clear();
        for (HeaderElement element : elements) {
            this.params.put(element.getName(), element.getValue());
        }
    }

    protected Map<String, String> getParameters() {
        return this.params;
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    public String getParameter(String name) {
        if (name == null) {
            return null;
        }
        return this.params.get(name.toLowerCase(Locale.ENGLISH));
    }

    @Override // khandroid.ext.apache.http.auth.AuthScheme
    public String getRealm() {
        return getParameter("realm");
    }
}