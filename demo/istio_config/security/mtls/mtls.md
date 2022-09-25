# Laboratorium - mTLS

1. Inicjalizacja Istio
```bash!
istioctl install --set profile=default
```

2. Inicjalizacja serwisów
```bash!
kubectl create ns foo
kubectl apply -f <(istioctl kube-inject -f samples/httpbin/httpbin.yaml) -n foo
kubectl apply -f <(istioctl kube-inject -f samples/sleep/sleep.yaml) -n foo
kubectl create ns bar
kubectl apply -f <(istioctl kube-inject -f samples/httpbin/httpbin.yaml) -n bar
kubectl apply -f <(istioctl kube-inject -f samples/sleep/sleep.yaml) -n bar
kubectl create ns legacy
kubectl apply -f samples/httpbin/httpbin.yaml -n legacy
kubectl apply -f samples/sleep/sleep.yaml -n legacy
```

3. Weryfikacja połączenia między serwisami `./demo/istio_config/security/mtls/mtls-check.sh`

## Weryfikacja wsparcia dla mTLS

Dla serwisów pochodzących z namespace'ów foo i bar uruchomiony jest mTLS, co można zaobserwować korzystając z następującej komendy:
```bash!
kubectl exec "$(kubectl get pod -l app=sleep -n foo -o jsonpath={.items..metadata.name})" -c sleep -n foo -- curl -s http://httpbin.foo:8000/headers -s | grep X-Forwarded-Client-Cert | sed 's/Hash=[a-z0-9]*;/Hash=<redacted>;/'
```
Natomiast dla serwisów z przestrzeci `legacy` nie zostały uruchomione sidecary, stąd poniższe zapytanie nie zwróci nagłówków:
```bash!
kubectl exec "$(kubectl get pod -l app=sleep -n foo -o jsonpath={.items..metadata.name})" -c sleep -n foo -- curl http://httpbin.legacy:8000/headers -s | grep X-Forwarded-Client-Cert
```

1. Ustawienie trybu mTLS **STRICT** dla całego systemu - serwisy wchodzące w skład Istio będą wymagać korzystania z mTLS.
```bash!
kubectl apply -f ./demo/istio_config/security/mtls/mtls-strict.yaml
```

Zweryfikować to można za pomocą skryptu `./demo/istio_config/security/mtls/mtls-check.sh`. Wszystkie zapytania kierowane z przestrzeni `legacy` do innych powinny zostać zablokowane.

Czyszczenie konfiguracji - `kubectl delete peerauthentication -n istio-system default`

2. Ustawienie trybu mTLS **STRICT** dla konkretnych serwisów
```bash!
kubectl apply -f ./demo/istio_config/security/mtls/mtls-workload.yaml
```

Zweryfikować to można za pomocą skryptu `./demo/istio_config/security/mtls/mtls-check.sh`. Wszystkie żądania kierowane z `legacy` do serwisu `httpbin` z przestrzeni `foo` powinny zostać zablokowane.

Czyszczenie konfiguracji: `kubectl delete -f ./demo/istio_config/security/mtls/mtls-workload.yaml`