-- Фильтр попытки отключения защитных механизмов

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get ('AuditKey')
    check_status = event:get('StatusExecution')
    operation = event:get('NameOperation')
    param1 = event:get ('Param1')
    param2 = event:get ('Param2')
    if (auid ~= 4294967295) and (key == 'audittools') and (check_status == 'yes') and ((operation == 'auditctl') and (param1 == '-e') and (param2 == '0')) or ((operation == 'systemctl') and (param1 == 'stop') and (param2 == 'kesl')) then
        return {auid=auid}
    end
end


-- Директория «Обнаружение T1562»

ID: 43ts44qv6
Children:
 - Filter: T1562
   ParentID: 43ts44qv6
   ID: hf7ye8kso
   Type: Filter
   Forking: true
 Type: Sequence
