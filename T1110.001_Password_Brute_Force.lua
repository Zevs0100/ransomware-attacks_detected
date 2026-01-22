-- Фильтры успешных и неудачных попыток аутентификации по SSH

function filter(event)
    auth = event:get ('Auth')
    hostname = event:get ('HostName')
    name_user = event:get ('NameUser')
    result_conn = event:get( 'ResultConn')
    if (auth == 'USER_AUTH') and (result_conn == 'failed') then 
        return {hostname=hostname, name_user=name_user}
    end
end

function filter(event)
    auth = event:get ('Auth')
    hostname = event:get ('HostName')
    name_user = event:get ('NameUser')
    result_conn = event:get( 'ResultConn')
    if (auth == 'USER_AUTH') and (result_conn == 'success') then 
        return {hostname=hostname, name_user=name_user}
    end
end


-- Директория «Обнаружение T1110.001»

ID: 43ts44qv6
Children:
-  Filter: T1110.001 (failed)
   ParentID: 43ts44qv6
   Expression: I-
        group_by [ep.hostname]
        window 20 last events or 5m threshold 15
   Variables:
    - Name: hostname_failed
      Expression: ep.hostname
     Type: Filter
     Forking: true
     Filter: T1110.001 (success)
     ParentID: 43ts44qv6
     Expression: vars.hostname_failed == ep.hostname
ID: ymfbmnziq
