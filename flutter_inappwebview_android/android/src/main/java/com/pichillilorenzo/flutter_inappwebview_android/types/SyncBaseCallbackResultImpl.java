package com.pichillilorenzo.flutter_inappwebview_android.types;

import androidx.annotation.CallSuper;
import androidx.annotation.Nullable;

import java.util.concurrent.CancellationException;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.concurrent.atomic.AtomicReference;

public class SyncBaseCallbackResultImpl<T> extends BaseCallbackResultImpl<T> {
  private final CountDownLatch latch = new CountDownLatch(1);
  private final AtomicReference<Completion<T>> completion = new AtomicReference<>();

  private static final class Completion<T> {
    @Nullable
    final T result;
    final boolean cancelled;

    Completion(@Nullable T result, boolean cancelled) {
      this.result = result;
      this.cancelled = cancelled;
    }
  }

  private boolean complete(@Nullable T result, boolean cancelled) {
    if (completion.compareAndSet(null, new Completion<>(result, cancelled))) {
      latch.countDown();
      return true;
    }
    return false;
  }

  public boolean cancel() {
    return complete(null, true);
  }

  public boolean isComplete() {
    return completion.get() != null;
  }

  @Nullable
  public T awaitResult(long timeout, TimeUnit unit) throws InterruptedException, TimeoutException {
    if (!latch.await(timeout, unit) && cancel()) {
      throw new TimeoutException();
    }
    Completion<T> outcome = completion.get();
    if (outcome.cancelled) {
      throw new CancellationException();
    }
    return outcome.result;
  }

  @CallSuper
  @Override
  public void defaultBehaviour(@Nullable T result) {
    complete(result, false);
  }

  @Override
  public void success(@Nullable Object obj) {
    if (isComplete()) {
      return;
    }
    try {
      T result = decodeResult(obj);
      boolean shouldRunDefaultBehaviour = result == null ? nullSuccess() : nonNullSuccess(result);
      if (isComplete()) {
        return;
      }
      if (shouldRunDefaultBehaviour) {
        defaultBehaviour(result);
      } else {
        complete(result, false);
      }
    } catch (RuntimeException e) {
      cancel();
      throw e;
    }
  }
  
  @CallSuper
  @Override
  public void error(String errorCode, @Nullable String errorMessage, @Nullable Object errorDetails) {
    complete(null, false);
  }

  @CallSuper
  @Override
  public void notImplemented() {
    if (!isComplete()) {
      defaultBehaviour(null);
    }
  }
}
