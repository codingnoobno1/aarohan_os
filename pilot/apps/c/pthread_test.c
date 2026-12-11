/* pthread, mutex, condition variable and thread-local storage. */
#include <pthread.h>
#include <stdint.h>

#include "check.h"

#define THREADS 4
#define ITERS 20000

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t cond = PTHREAD_COND_INITIALIZER;
static long counter;
static int ready;
static __thread long tls_value;

static void *worker(void *arg)
{
    long id = (long)(intptr_t)arg;
    tls_value = id * 1000;

    pthread_mutex_lock(&lock);
    while (!ready)
        pthread_cond_wait(&cond, &lock);
    pthread_mutex_unlock(&lock);

    for (int i = 0; i < ITERS; i++) {
        pthread_mutex_lock(&lock);
        counter++;
        pthread_mutex_unlock(&lock);
    }
    /* TLS must still hold this thread's own value. */
    return (void *)(intptr_t)(tls_value == id * 1000);
}

int main(void)
{
    pthread_t t[THREADS];
    tls_value = -1;
    int created = 1;
    for (long i = 0; i < THREADS; i++)
        created &= pthread_create(&t[i], NULL, worker, (void *)(intptr_t)(i + 1)) == 0;
    CHECK(created, "pthread_create x4");

    pthread_mutex_lock(&lock);
    ready = 1;
    pthread_cond_broadcast(&cond);
    pthread_mutex_unlock(&lock);

    int tls_ok = 1;
    for (int i = 0; i < THREADS; i++) {
        void *r = NULL;
        pthread_join(t[i], &r);
        tls_ok &= r == (void *)1;
    }
    CHECK(counter == (long)THREADS * ITERS, "mutex-protected counter");
    CHECK(tls_ok, "__thread TLS per thread");
    CHECK(tls_value == -1, "main thread TLS untouched");
    return PILOT_RESULT("pthread_test");
}
