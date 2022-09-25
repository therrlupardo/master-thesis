# Laboratorium - JWT

1. Udostępnienie serwisu `httpbin.foo` jako `ingressgateway`
```bash!
kubectl apply -f ./demo/istio_config/security/jwt/jwt-ingress.yaml
```

2. Dodanie wymogu korzystania z autoryzowanych tokenów JWT


```bash!
kubectl apply -f ./demo/istio_config/security/jwt/jwt-request-authentication.yaml
```

Do weryfikacji konieczne będzie ustawienie zmiennych środowiskowych za pomocą skryptu: `./demo/security/init_env.sh`.

Zweryfikować działanie autoryzacji można poprzez następujące komendy:
* poprawny token:
```bash!
TOKEN=$(curl https://raw.githubusercontent.com/istio/istio/release-1.15/security/tools/jwt/samples/demo.jwt -s)
curl --header "Authorization: Bearer $TOKEN" "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"
```
> 200
* niepoprawny token
```bash!
curl --header "Authorization: Bearer deadbeef" "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"
```
> 401

Nie wymusi to jednak stosowania jakiegokolwiek tokenu! Żadania bez żadnego też będą akceptowane!
> ```bash!
> curl "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"
> ```
>
> 200
> 

3. Dodatnie wymogu korzystania z poprawnego tokena JWT

```bash!
kubectl apply -f ./demo/istio_config/security/jwt/jwt-valid-token.yaml
```

Ponownie wykonujemy komendę z poprzedniego punktu:
`curl "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"` - tym razem zwróci 403.

4. Przykład blokowania dostępu do konkretnych usług w oparciu o role zapisane w tokenie

```bash
kubectl apply -f ./demo/istio_config/security/jwt/jwt-roles.yaml
```

Definicja zmiennych zawierający tokeny JWT:
```bash
TOKEN_WITH_ROLES=$(curl https://raw.githubusercontent.com/istio/istio/release-1.15/security/tools/jwt/samples/groups-scope.jwt -s) && echo "$TOKEN_GROUP" | cut -d '.' -f2 - | base64 --decode -

TOKEN_WITHOUT_ROLES=$(curl https://raw.githubusercontent.com/istio/istio/release-1.15/security/tools/jwt/samples/demo.jwt -s) && echo "$TOKEN" | cut -d '.' -f2 - | base64 --decode -
```

Dla tokenu zawierającego wymaganą rolę zwrócony zostanie kod 200:

```bash
curl --header "Authorization: Bearer $TOKEN_WITH_ROLES" "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"
```

A dla tokenu bez roli, 403:
```bash
curl --header "Authorization: Bearer $TOKEN_WITHOUT_ROLES" "$INGRESS_HOST:$INGRESS_PORT/headers" -s -o /dev/null -w "%{http_code}\n"
```

Czyszczenie konfiguracji:
`kubectl delete -f ./demo/istio_config/security/jwt/jwt-roles.yaml`