-- Фильтр шифрования данных

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get ('AuditKey')
    new_name = event:get ('NewNameFile')
    old_name = event: get ('PastNameFile') 
    operation = event:get('NameOperation')
    check_status = event:get ('StatusExecution')
    if (auid ~= 4294967295) and (key == 'filencr-home') and (check_status == 'yes') and (operation == 'mv') then
        return {new_name=new_name, auid=auid}
    end
end


-- Директория «Обнаружение T1486»

ID: 43ts44qv6
Children:
-   Filter: T1486
    ParentID: 43ts44qv6
    Expression: I-
        group_by [ep.hostname]
        window 20 last events
        or 10m threshold 10
    ID: hf7ye8ks0
    Type: Filter
    Forking: true
Type: Sequence
